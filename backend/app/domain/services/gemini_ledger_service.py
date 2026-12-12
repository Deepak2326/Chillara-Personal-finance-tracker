"""Gemini integration for transaction extraction.

This module deliberately has no database dependency. Gemini can propose a
validated transaction shape, but only the normal transaction endpoint may
create a ledger entry after the user confirms it.
"""

from datetime import date

from fastapi import HTTPException, status

from app.core.config import settings
from app.domain.schemas.ai import VoiceTransactionProposal


class GeminiLedgerService:
    def propose_from_transcript(
        self, transcript: str, reference_date: date
    ) -> VoiceTransactionProposal:
        if not settings.gemini_api_key:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Voice capture is not configured yet.",
            )

        # Import lazily so the API can still run without the optional AI package
        # while the integration is not enabled.
        from google import genai
        from google.genai import types

        prompt = f"""Extract one financial transaction from the user's transcript.
Reference date: {reference_date.isoformat()}.
Use the reference date to resolve relative dates such as today or yesterday.
Amounts must be positive. Do not invent values. If a fact is uncertain, lower
confidence and keep needs_confirmation true. This output is only a proposal;
it will never be written directly to the user's ledger.

Transcript: {transcript}"""

        try:
            client = genai.Client(api_key=settings.gemini_api_key)
            response = client.models.generate_content(
                model=settings.gemini_model,
                contents=prompt,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    response_schema=VoiceTransactionProposal,
                    temperature=0,
                ),
            )
            return VoiceTransactionProposal.model_validate_json(response.text)
        except HTTPException:
            raise
        except Exception as exc:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Could not extract a transaction from that voice entry.",
            ) from exc
