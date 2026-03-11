import os
import json
import datetime
import numpy as np
from typing import List, Dict, Any, Optional
from abc import ABC, abstractmethod
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import uvicorn

# --- นำ Logic เดิมของคุณมาปรับเป็น Service ---

class IEmbeddingService(ABC):
    @abstractmethod
    def load_model(self): pass
    @abstractmethod
    def get_sentence_vector(self, sentence: str) -> np.ndarray: pass

class Word2VecEmbeddingService(IEmbeddingService):
    def __init__(self, model_name: str = 'ltw2v'):
        from pythainlp.word_vector import WordVector
        from pythainlp.tokenize import word_tokenize
        self.model_name = model_name
        self.word_tokenize = word_tokenize
        self.model = None

    def load_model(self):
        from pythainlp.word_vector import WordVector
        wrapper = WordVector(model_name=self.model_name)
        self.model = wrapper.model
        self.vector_size = self.model.vector_size

    def get_sentence_vector(self, sentence: str) -> np.ndarray:
        tokens = self.word_tokenize(sentence, engine='newmm')
        vectors = [self.model[token] for token in tokens if token in self.model]
        if not vectors: return np.zeros(self.vector_size)
        return np.mean(vectors, axis=0)

class GroqChatService:
    def __init__(self, api_key: str, model_name: str):
        from groq import Groq
        self.client = Groq(api_key=api_key)
        self.model_name = model_name

    def get_response(self, messages_history: List[Dict[str, str]]) -> str:
        completion = self.client.chat.completions.create(
            messages=messages_history,
            model=self.model_name,
            temperature=0.7,
        )
        return completion.choices[0].message.content

# --- FastAPI Setup ---
app = FastAPI()
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

# --- Global Variables (รันครั้งเดียวตอนเริ่ม) ---
# อย่าลืมเปลี่ยน API Key ของคุณตรงนี้
GROQ_API_KEY = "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" 
embedding = Word2VecEmbeddingService()
embedding.load_model()
chat_service = GroqChatService(api_key=GROQ_API_KEY, model_name="llama-3.3-70b-versatile")

# โหลด Knowledge Base
with open("knowledge_base.txt", "r", encoding="utf-8") as f:
    kb_content = f.read()

system_prompt = {
    "role": "system",
    "content": f"คุณคือผู้เชี่ยวชาญด้านเพศศึกษาสำหรับวัยรุ่น ให้ใช้กระบวนการ Chain of Thought: 1.วิเคราะห์ข้อมูล 2.ซักถามเพิ่มเติม 3.ให้คำแนะนำเบื้องต้น\n\nความรู้ของคุณ:\n{kb_content}"
}

history = [system_prompt]

class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
async def chat(request: ChatRequest):
    try:
        history.append({"role": "user", "content": request.message})
        response = chat_service.get_response(history)
        history.append({"role": "assistant", "content": response})
        return {"reply": response}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)