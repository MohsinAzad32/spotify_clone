from pydantic import BaseModel


class User_Login(BaseModel):
    email:str
    password:str