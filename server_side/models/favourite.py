
from sqlalchemy import Column,Text,ForeignKey
from models.base import Base
from sqlalchemy.orm import relationship

class Favourite(Base):
    __tablename__='favourites'
    id=Column(Text,primary_key=True)
    song_id=Column(Text,ForeignKey("songs.id"))
    user_id=Column(Text,ForeignKey("user.id"))

    song=relationship('Song')
    user=relationship('User',back_populates='favourites')