from pydantic import BaseModel


class FavouritSong(BaseModel):
    song_id:str