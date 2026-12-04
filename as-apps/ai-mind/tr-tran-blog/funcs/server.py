# NLLB-200 local translate server (CPU, ctranslate2 int8). Run: NLLB_DIR=<model folder> uvicorn server:app --host 127.0.0.1 --port 8000  (in this folder)
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import ctranslate2, re
from transformers import AutoTokenizer

import os
MODEL_DIR = os.environ.get("NLLB_DIR", r"C:\nllb-model-3.3b")

app = FastAPI()

translator = ctranslate2.Translator(
    MODEL_DIR,
    device="cpu",
    compute_type="int8",
    inter_threads=2,
    intra_threads=2,
)
tokenizer = AutoTokenizer.from_pretrained(MODEL_DIR)


class TranslateRequest(BaseModel):
    text: str
    source: str = "eng_Latn"
    target: str = "spa_Latn"


CJK_RE  = re.compile(r'[^\x00-\x7F]')  # any non-ASCII char → treat as CJK-style

def _split(text: str) -> list:
    # CJK: split on punctuation only (no space required between sentences)
    if CJK_RE.search(text):
        parts = re.split(r'(?<=[。！？])', text)
    else:
        parts = re.split(r'(?<=[.!?])\s+', text)
    return [s.strip() for s in parts if s.strip()]


def _translate_one(text: str, src: str, tgt: str) -> str:
    tokenizer.src_lang = src
    tokens = tokenizer.convert_ids_to_tokens(tokenizer.encode(text))
    result = translator.translate_batch(
        [tokens],
        target_prefix=[[tgt]],
        max_decoding_length=512,
        beam_size=4,
    )
    ids = tokenizer.convert_tokens_to_ids(result[0].hypotheses[0][1:])
    return tokenizer.decode(ids, skip_special_tokens=True, clean_up_tokenization_spaces=True)


@app.post("/translate")
def translate(req: TranslateRequest):
    if not req.text.strip():
        raise HTTPException(status_code=400, detail="Empty text")
    chunks    = _split(req.text) or [req.text]
    sep       = "" if CJK_RE.search(req.text) else " "
    return {"translation": sep.join(_translate_one(c, req.source, req.target) for c in chunks)}


@app.get("/health")
def health():
    return {"status": "ok"}
