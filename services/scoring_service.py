import Levenshtein

def pronunciation_score(reference: str, spoken: str) -> float:
    reference = reference.lower().strip()
    spoken = spoken.lower().strip()

    distance = Levenshtein.distance(reference, spoken)
    max_len = max(len(reference), len(spoken))

    if max_len == 0:
        return 0.0

    score = max(0, 100 - (distance / max_len * 100))
    return round(score, 2)
