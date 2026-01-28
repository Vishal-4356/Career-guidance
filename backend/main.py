from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
from passlib.context import CryptContext
from sqlalchemy import create_engine, Column, Integer, String
from sqlalchemy.orm import sessionmaker, declarative_base, Session
import uvicorn

# =========================
# APP SETUP
# =========================
app = FastAPI(title="AI Career Advisor")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =========================
# DATABASE SETUP
# =========================
DATABASE_URL = "sqlite:///career_ai.db"

engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False}
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# =========================
# DATABASE MODELS
# =========================
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    password = Column(String)

Base.metadata.create_all(bind=engine)

# =========================
# REQUEST MODELS
# =========================
class LoginRequest(BaseModel):
    username: str
    password: str

class CareerRequest(BaseModel):
    role: str
    location: Optional[str] = ""
    cgpa: float
    user_skills: List[str]

# =========================
# DEPENDENCY
# =========================
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# =========================
# AUTH HELPERS
# =========================
def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(password: str, hashed: str) -> bool:
    return pwd_context.verify(password, hashed)

# =========================
# AUTH APIs
# =========================
@app.post("/register")
def register(req: LoginRequest, db: Session = Depends(get_db)):
    if db.query(User).filter(User.username == req.username).first():
        return {"error": "User already exists"}

    user = User(
        username=req.username,
        password=hash_password(req.password)
    )

    db.add(user)
    db.commit()
    db.refresh(user)
    return {"message": "Registered successfully", "user_id": user.id}

@app.post("/login")
def login(req: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.username == req.username).first()

    if not user or not verify_password(req.password, user.password):
        return {"error": "Invalid credentials"}

    return {"message": "Login successful", "user_id": user.id}

# =========================
# DOMAIN TEMPLATES (Fixed Deep Links)
# =========================
DOMAIN_TEMPLATES = {
    "frontend": {
        "skills": ["HTML", "CSS", "JavaScript", "React", "TypeScript", "Git", "UI/UX"],
        "steps": ["Learn HTML, CSS, JS", "Build responsive layouts", "Learn React", "Create portfolio"],
        "courses": [{"title": "Meta Front-End Developer", "platform": "Coursera", "difficulty": "medium", "link": "https://www.coursera.org/professional-certificates/meta-front-end-developer"}],
        "top_certification": {"title": "Meta Front-End Certificate", "link": "https://www.coursera.org/professional-certificates/meta-front-end-developer"},
        "internships": ["https://internshala.com"]
    },
    "backend": {
        "skills": ["Python", "Java", "Node.js", "Databases", "APIs", "Docker", "Authentication"],
        "steps": ["Learn backend language", "Work with databases", "Build REST APIs", "Add authentication"],
        "courses": [{"title": "Meta Back-End Developer", "platform": "Coursera", "difficulty": "medium", "link": "https://www.coursera.org/professional-certificates/meta-back-end-developer"}],
        "top_certification": {"title": "Google Backend Engineering", "link": "https://www.coursera.org/professional-certificates/google-it-automation"},
        "internships": ["https://internshala.com"]
    },
    "data": {
        "skills": ["Python", "SQL", "Pandas", "Machine Learning", "Statistics", "Data Viz"],
        "steps": ["Learn Python & SQL", "Master Data Analysis", "Learn ML Models", "Build Data Projects"],
        "courses": [{"title": "Google Data Analytics", "platform": "Coursera", "difficulty": "medium", "link": "https://www.coursera.org/professional-certificates/google-data-analytics"}],
        "top_certification": {"title": "IBM Data Science Professional", "link": "https://www.coursera.org/professional-certificates/ibm-data-science"},
        "internships": ["https://internshala.com"]
    },
    "cyber": {
        "skills": ["Networking", "Linux", "Penetration Testing", "Ethical Hacking", "Security Auditing"],
        "steps": ["Understand Networking", "Master Linux", "Learn Security Tools", "Practice Pentesting"],
        "courses": [{"title": "Google Cybersecurity", "platform": "Coursera", "difficulty": "medium", "link": "https://www.coursera.org/professional-certificates/google-cybersecurity"}],
        "top_certification": {"title": "CompTIA Security+", "link": "https://www.coursera.org/specializations/cyber-security"},
        "internships": ["https://internshala.com"]
    }
}

# =========================
# HELPERS (Maintained logic)
# =========================
def cgpa_level(cgpa):
    if cgpa < 6: return "foundation"
    elif cgpa <= 7.5: return "intermediate"
    return "advanced"

def job_links(role, location):
    q = role.replace(" ", "+")
    l = location.replace(" ", "+") if location else "Remote"
    return [
        {"platform": "Internshala", "link": f"https://internshala.com/internships/{q}-internship"},
        {"platform": "LinkedIn", "link": f"https://www.linkedin.com/jobs/search/?keywords={q}&location={l}"},
        {"platform": "Indeed", "link": f"https://www.indeed.com/jobs?q={q}&l={l}"}
    ]

# =========================
# ROLE MAPPING (Handles all 100+ roles)
# =========================
def map_role_to_domain(role: str) -> str:
    r = role.lower()
    if any(k in r for k in ["front", "react", "angular", "vue", "ui", "ux", "design", "graphic", "motion", "web3", "wordpress"]):
        return "frontend"
    if any(k in r for k in ["back", "node", "php", "laravel", "ruby", "asp.net", "api", "middleware", "golang", "rust", "c++", "java", "software engineer", "devops", "cloud"]):
        return "backend"
    if any(k in r for k in ["data", "ai", "machine", "intelligence", "nlp", "vision", "scientist", "analyst", "database", "big data", "quantum"]):
        return "data"
    if any(k in r for k in ["security", "hacker", "cyber", "penetration", "soc", "incident", "ethical"]):
        return "cyber"
    return "backend"

# =========================
# CAREER API
# =========================
@app.post("/role-path-and-jobs")
def get_career_path(req: CareerRequest):
    domain = map_role_to_domain(req.role)
    template = DOMAIN_TEMPLATES.get(domain)

    user_skills = {s.lower() for s in req.user_skills}
    required = template["skills"]

    matching = [s for s in required if s.lower() in user_skills]
    missing = [s for s in required if s.lower() not in user_skills]

    score = int(len(matching) / len(required) * 100) if required else 0

    return {
        "match_score": score,
        "cgpa_level": cgpa_level(req.cgpa),
        "matching_skills": matching,
        "missing_skills_ranked": missing,
        "required_skills": required,
        "learning_steps": template["steps"],
        "recommended_courses_ranked": template["courses"],
        "top_certification": template["top_certification"],
        "internships": template["internships"],
        "job_openings_ranked": job_links(req.role, req.location)
    }

# =========================
# EXECUTION
# =========================
if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=False)