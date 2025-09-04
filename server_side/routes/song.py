import uuid
import cloudinary
from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy.orm import Session
from database import get_db
from middleware.auth_middleware import auth_middleware
import cloudinary.uploader

from models.favourite import Favourite
from models.song import Song
from pydantic_schemas.favourite_song import FavouritSong
from sqlalchemy.orm import joinedload



router=APIRouter()

cloudinary.config( 
    cloud_name = "dtwwwevax", 
    api_key = "949647171639969", 
    api_secret = "k6ciX-PP4K6rR9kCeElBucy5EGo", # Click 'View API Keys' above to copy your API secret
    secure=True
)

@router.post('/upload',status_code=201)
def upload_song(song:UploadFile=File(...),thumbnail:UploadFile=File(...),
                artist:str=Form(...)
                ,song_name:str=Form(...)
                ,hex_code:str=Form(...),
                db:Session=Depends(get_db),
                auth_dixt=Depends(auth_middleware)):
    song_id=str(uuid.uuid4())
    song_result=cloudinary.uploader.upload(song.file,resource_type='auto',folder=f'songs/{song_id}')
   
    thumbnail_res=cloudinary.uploader.upload(thumbnail.file,resource_type='image',folder=f'songs/{song_id}')
   
    new_song=Song(
        id=song_id,
        song_name=song_name,
        artist=artist,
        hex_code=hex_code,
        song_url=song_result['url'],
        thumbnail_url=thumbnail_res['url'],
    )

    db.add(new_song)
    db.commit()
    db.refresh(new_song)
    return new_song



@router.get('/list')
def list_songs(db:Session=Depends(get_db),auth_details=Depends(auth_middleware)):
    songs=db.query(Song).all()
    return songs;



@router.post('/favorite')
def favourite_song(song:FavouritSong,db:Session=Depends(get_db),
                   auth_details=Depends(auth_middleware)):
    #song is already favourit then remove otherwise add to favourite
    user_id=auth_details['uid']
    fav_song=db.query(Favourite).filter(Favourite.song_id==song.song_id,
                                           Favourite.user_id==user_id).first()
    if fav_song:
        db.delete(fav_song)
        db.commit()
        return {'message':False}
    else:
        new_fav=Favourite(id=str(uuid.uuid4()),song_id=song.song_id,user_id=user_id)
        db.add(new_fav)
        db.commit()
        return {'message':True}

@router.get('/list/favorites')
def list_fav_songs(db:Session=Depends(get_db),auth_details=Depends(auth_middleware)):
    user_id=auth_details['uid']
    fav_songs=db.query(Favourite).filter(Favourite.user_id==user_id).options(
        joinedload(Favourite.song),
        joinedload(Favourite.user)
        ).all()
    return fav_songs