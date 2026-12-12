from datetime import date
from decimal import Decimal

import pytest
from pydantic import ValidationError

from app.domain.schemas.ai import VoiceTransactionProposal


def test_voice_proposal_requires_confirmation_and_accepts_valid_data():
    proposal = VoiceTransactionProposal(
        transaction_type="expense",
        amount=Decimal("450.00"),
        transaction_date=date(2026, 9, 8),
        merchant="Zomato",
        confidence=0.92,
    )

    assert proposal.needs_confirmation is True
    assert proposal.amount == Decimal("450.00")


def test_voice_proposal_rejects_non_positive_amounts():
    with pytest.raises(ValidationError):
        VoiceTransactionProposal(
            transaction_type="expense",
            amount=Decimal("0"),
            transaction_date=date(2026, 9, 8),
            confidence=0.5,
        )
