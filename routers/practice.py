from fastapi import APIRouter, UploadFile, File, Form
from services.speech_service import speech_to_text
from services.scoring_service import pronunciation_score

router = APIRouter(prefix="/api/practice", tags=["Practice"])

@router.post("/submit")
async def submit_practice(
    audio: UploadFile = File(...),
    sentence_id: int = Form(...),
    reference_text: str = Form(...)
):
    # 1. Save audio
    audio_path = f"temp/{audio.filename}"
    with open(audio_path, "wb") as f:
        f.write(await audio.read())

    # 2. Speech to text
    spoken_text = speech_to_text(audio_path)

    # 3. Score
    score = pronunciation_score(reference_text, spoken_text)

    # 4. (Optional) save DB here

    return {
        "sentenceId": sentence_id,
        "referenceText": reference_text,
        "spokenText": spoken_text,
        "score": score
    }
