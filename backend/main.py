import base64
import json
import os

import httpx
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="CalSnap AI")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

API_KEY = os.getenv("GEMINI_API_KEY")
MODEL = os.getenv("GEMINI_MODEL", "gemini-3.7-flash")


@app.get("/")
async def home():
    return {"service": "CalSnap AI", "status": "running"}


@app.post("/analyze-food")
async def analyze_food(image: UploadFile = File(...)):

    if not API_KEY:
        raise HTTPException(503, "AI service is not configured.")

    if image.content_type not in [
        "image/jpeg", "image/png", "image/webp"
    ]:
        raise HTTPException(415, "Upload JPG, PNG or WEBP.")

    raw = await image.read()

    if not raw or len(raw) > 8 * 1024 * 1024:
        raise HTTPException(400, "Image must be under 8 MB.")

    prompt = """
Analyze this food photograph.

Estimate the visible food, serving size and nutrition.

Return ONLY JSON:
{
 "is_food": true,
 "food_name": "Food name",
 "portion": "Estimated serving",
 "calories_kcal": 0,
 "protein_g": 0,
 "carbs_g": 0,
 "fat_g": 0,
 "fiber_g": 0,
 "confidence": "low",
 "notes": "Estimation assumptions"
}

If it is not food, set is_food to false.
All nutrition values must be non-negative estimates.
"""

    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        + MODEL + ":generateContent?key=" + API_KEY
    )

    payload = {
        "contents": [{
            "parts": [
                {"text": prompt},
                {
                    "inline_data": {
                        "mime_type": image.content_type,
                        "data": base64.b64encode(raw).decode()
                    }
                }
            ]
        }],
        "generationConfig": {
            "temperature": 0.2,
            "responseMimeType": "application/json"
        }
    }

    try:
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.post(url, json=payload)
            response.raise_for_status()
            result = response.json()

        text = result["candidates"][0]["content"]["parts"][0]["text"]
        data = json.loads(text)

        if not data.get("is_food", False):
            return {
                "is_food": False,
                "message": data.get("notes", "Food not detected.")
            }

        return data

    except httpx.HTTPError:
        raise HTTPException(502, "AI service connection failed.")
    except (KeyError, IndexError, ValueError):
        raise HTTPException(502, "Could not read AI result.")

