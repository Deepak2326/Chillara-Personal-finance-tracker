"""AI-assisted features that return suggestions, never authoritative totals."""

from datetime import date

from fastapi import APIRouter, Depends

from app.core.security import get_current_user_id
from app.domain.schemas.ai import VoiceTransactionProposal, VoiceTransactionRequest
from app.domain.services.gemini_ledger_service import GeminiLedgerService

router = APIRouter(prefix="/ai", tags=["AI assistance"])


@router.post("/voice-transaction-proposals", response_model=VoiceTransactionProposal)
async def propose_voice_transaction(
    data: VoiceTransactionRequest,
    _: str = Depends(get_current_user_id),
) -> VoiceTransactionProposal:
    """Return a validated transaction proposal for the user to review.

    This endpoint does not receive a database session and cannot create or
    change a transaction. The app must send a confirmed proposal through the
    regular transaction creation endpoint.
    """
    return GeminiLedgerService().propose_from_transcript(
        transcript=data.transcript,
        reference_date=data.reference_date or date.today(),
    )
