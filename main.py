from fastapi import FastAPI, UploadFile, Form
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import whisper
import tempfile
import os
import subprocess
import re
from rapidfuzz import fuzz

# ===============================
# APP
# ===============================
app = FastAPI(title="AI Pronunciation Scoring - PRO")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ===============================
# LOAD WHISPER
# ===============================
model = whisper.load_model("base")

# ===============================
# MODELS
# ===============================
class WordResult(BaseModel):
    word: str
    correct: bool
    similarity: int

class ScoreResponse(BaseModel):
    score: int
    spoken_text: str
    words: list[WordResult]

# ===============================
# UTILS
# ===============================
def normalize(text: str) -> str:
    text = text.lower()
    text = re.sub(r"[^\w\s]", "", text)
    return text.strip()

def is_spelling_like(spoken: str) -> bool:
    words = spoken.strip().split()

    # Nhiều chữ đơn lẻ → đánh vần
    single_letters = [w for w in words if len(w) == 1]
    if len(single_letters) >= 3:
        return True

    # pattern kiểu: p o o r
    if re.fullmatch(r"([a-z]\s+){2,}[a-z]", spoken.lower()):
        return True

    return False

def score_words(
    expected: str,
    spoken: str,
    word_threshold: int = 80,
    sentence_threshold: int = 55,
):
    exp_words = normalize(expected).split()
    spk_words = normalize(spoken).split()

    # ❌ Không nói gì
    if not spk_words:
        return 0, [
            {"word": w, "correct": False, "similarity": 0}
            for w in exp_words
        ]

    # ❌ ĐÁNH VẦN
    if is_spelling_like(spoken):
        return 0, [
            {"word": w, "correct": False, "similarity": 0}
            for w in exp_words
        ]

    # ❌ NÓI KHÔNG LIÊN QUAN TOÀN CÂU
    overall_similarity = fuzz.token_set_ratio(expected, spoken)
    if overall_similarity < sentence_threshold:
        return 0, [
            {"word": w, "correct": False, "similarity": 0}
            for w in exp_words
        ]

    results = []
    total_similarity = 0

    # 🔥 So khớp ĐÚNG THỨ TỰ
    for i, exp in enumerate(exp_words):
        if i < len(spk_words):
            sim = fuzz.ratio(exp, spk_words[i])
        else:
            sim = 0

        sim = int(round(sim))
        total_similarity += sim

        results.append({
            "word": exp,
            "correct": sim >= word_threshold,
            "similarity": sim
        })

    score = int(round(total_similarity / len(exp_words)))
    return score, results

def convert_audio(input_path: str) -> str:
    output_path = input_path.replace(".wav", "_16k.wav")

    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-i", input_path,
            "-ac", "1",
            "-ar", "16000",
            output_path
        ],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL
    )

    return output_path

# ===============================
# API
# ===============================
@app.post("/practice/score", response_model=ScoreResponse)
async def practice_score(
    sentence: str = Form(...),
    audio: UploadFile = Form(...)
):
    with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as tmp:
        tmp.write(await audio.read())
        raw_audio = tmp.name

    fixed_audio = None

    try:
        fixed_audio = convert_audio(raw_audio)

        result = model.transcribe(
            fixed_audio,
            language="en",
            fp16=False,
            temperature=0.0
        )

        spoken_text = result.get("text", "").strip()
        score, words = score_words(sentence, spoken_text)

        return {
            "score": score,
            "spoken_text": spoken_text,
            "words": words
        }

    except Exception as e:
        print("AI ERROR:", e)

        return {
            "score": 0,
            "spoken_text": "",
            "words": [
                {"word": w, "correct": False, "similarity": 0}
                for w in normalize(sentence).split()
            ]
        }

    finally:
        for f in [raw_audio, fixed_audio]:
            if f and os.path.exists(f):
                os.remove(f)
