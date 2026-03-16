import os
from sqlalchemy.orm import Session
from app.database import SessionLocal, engine
from app.models.user import User, Role, AppRole
from passlib.context import CryptContext
from dotenv import load_dotenv
from app.id_generator import generate_id

load_dotenv()

# Setup password hashing (must match your app's logic)
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def seed_data():
    db: Session = SessionLocal()
    try:
        print("--- Initializing Superuser and Roles ---")

        admin_role = db.query(Role).filter(Role.name == AppRole.SUPERUSER).first()
        if not admin_role:
            admin_role = Role(id=generate_id(db, "roles"), name=AppRole.SUPERUSER, is_superuser=True)
            db.add(admin_role)
            db.flush()
            print(f"✅ Created '{AppRole.SUPERUSER}' role.")
        else:
            print(f"ℹ️ '{AppRole.SUPERUSER}' role already exists.")

        user_role = db.query(Role).filter(Role.name == AppRole.USER).first()
        if not user_role:
            user_role = Role(id=generate_id(db, "roles"), name=AppRole.USER, is_superuser=False)
            db.add(user_role)
            print(f"✅ Created '{AppRole.USER}' role.")
        else:
            print(f"ℹ️ '{AppRole.USER}' role already exists.")

        db.flush()

        first_name = "Admin"
        last_name = "Admin"
        admin_username = "admin"
        admin_pass = "admin123"
        
        superuser = db.query(User).filter(User.username == admin_username).first()
        if not superuser:
            hashed_password = pwd_context.hash(admin_pass)
            superuser = User(
                id=generate_id(db, "users"),
                username=admin_username,
                hashed_password=hashed_password,
                first_name=first_name,
                last_name=last_name
            )
            superuser.roles.append(admin_role)
            db.add(superuser)
            db.flush()
            print(f"🚀 Superuser created! Email: {admin_username} | Pass: {admin_pass}")
        else:
            print(f"ℹ️ Superuser {admin_username} already exists.")
        
        db.commit()

    except Exception as e:
        print(f"❌ Error seeding data: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    seed_data()