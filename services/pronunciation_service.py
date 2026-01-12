import subprocess
import os
os.environ["PATH"] += os.pathsep + r"C:\ffmpeg\ffmpeg-8.0.1-essentials_build\bin"

import whisper
import Levenshtein

model = whisper.load_model("base")

def convert_to_wav(input_path: str) -> str:
    output_path = input_path.replace(".mp3", ".wav")

    command = [
        "ffmpeg",
        "-y",
        "-i", input_path,
        "-ar", "16000",
        "-ac", "1",
        output_path
    ]

    subprocess.run(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return output_path


def speech_to_text(audio_path: str) -> str:
    if audio_path.endswith(".mp3"):
        audio_path = convert_to_wav(audio_path)

    result = model.transcribe(audio_path, language="en")
    return result["text"].strip().lower()


def pronunciation_score(reference: str, spoken: str) -> float:
    distance = Levenshtein.distance(reference, spoken)
    max_len = max(len(reference), len(spoken))
    return round((1 - distance / max_len) * 100, 2)
