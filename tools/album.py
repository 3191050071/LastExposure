"""Master the six seamless loops as stand-alone FLAC tracks with a printed sleeve."""
from pathlib import Path
import shutil, sys, subprocess, zipfile, hashlib
from soundlab import sf, np, SR
import imageio_ffmpeg

project=Path(__file__).resolve().parents[1]
out=project.parent/'LastExposure-build'
album=out/'留影 - 游戏原声'
sleeve=project/'captures'
master=sleeve/'masters'
tracks=[
    ('theme','留影','Last Exposure','布包琴槌敲出四个音。在照片墙的背后，弦乐已经比琴慢了半步。'),
    ('afterimage','底片上的人','Afterimage','把钢琴尾音倒放，和弓弦的摩擦声接在一起。它在店里慢慢浮起，安静时也在。'),
    ('chase','空椅','The Empty Chair','把四音动机压到急促的低音里。快门张开，脚步声穿过两扇门。'),
    ('homecoming','全家福','Homecoming','同一段旋律换了结尾。听听八音盒最后停在哪个音上。'),
    ('overtime','午夜加洗','Night Shift','五拍一小节，三步一停，两步一停。把快门回弹声当作拍子。'),
    ('callback','回拨','The Last Coin','三拍子的巷口。两股相邻的电话音渐渐退去，钢琴从雨里把四个音接回来。')
]
ffmpeg=imageio_ffmpeg.get_ffmpeg_exe()

def audio(index,stem,title,english):
    x,r=sf.read(master/(stem+'.wav'),dtype='float32')
    assert r==SR and x.shape[1]==2 and np.isfinite(x).all()
    # Preserve the score in the game. Give the listening copies soft tape edges.
    n=int(.408*r)
    x[:n]*=np.sin(np.linspace(0,np.pi/2,n,dtype='f'))[:,None]**2
    n=int(2.136*r)
    x[-n:]*=np.cos(np.linspace(0,np.pi/2,n,dtype='f'))[:,None]**2
    f=master/(stem+'_24.wav')
    sf.write(f,x,r,subtype='PCM_24')
    final=album/(f'{index:02d} - {title}.flac')
    args=[ffmpeg,'-nostdin','-v','error','-y','-i',str(f),'-i',str(sleeve/'album_front.jpg'),
          '-map','0:a','-map','1:v','-c:a','flac','-compression_level','8','-c:v','copy','-disposition:v','attached_pic',
          '-metadata:s:v','title=Album cover','-metadata:s:v','comment=Cover (front)',
          '-metadata','album=留影 · 游戏原声','-metadata','artist=Codex','-metadata','album_artist=Codex',
          '-metadata','date=2026','-metadata','genre=Soundtrack','-metadata','track='+str(index)+'/6',
          '-metadata','title='+title,'-metadata','comment=Last Exposure / '+english,str(final)]
    subprocess.run(args,check=True)
    info=sf.info(final)
    y,rr=sf.read(final,dtype='float32')
    assert info.subtype=='PCM_24' and rr==r and y.shape==x.shape and np.max(np.abs(x-y))<.00000023
    assert b'\xff\xd8\xff' in final.read_bytes()[:2500000]
    print(index,title,info.subtype,round(len(x)/r,3),'s',final.stat().st_size,flush=True)
    return final,len(x)/r

def run():
    album.mkdir(parents=True,exist_ok=True)
    files=[]
    for filename,local in [('封面.jpg','album_front.jpg'),('封底.jpg','album_back.jpg')]:
        f=album/filename
        shutil.copyfile(sleeve/local, f)
        files.append(f)
    notes=['留影　 LAST EXPOSURE','游戏原声　　YA – 0917　　24-bit / 44.1 kHz / 立体声','','永安照相馆，北桥巷十七号。','从 D 小调的四个音开始，把同一个故事冲洗六遍。','']
    playlist=['#EXTM3U']
    seconds=0.
    for i,(key,zh,en,note) in enumerate(tracks,1):
        f,duration=audio(i,key,zh,en)
        seconds+=duration
        m,s=divmod(round(duration),60)
        notes.extend([f'{i:02d}　{zh}　 /　 {en}　 {m:02d}:{s:02d}',note,''])
        playlist.extend([f'#EXTINF:{round(duration)},Codex - {zh}',f.name])
        files.append(f)
    notes.extend(['作曲与合成　Codex','视觉画面取自游戏，肖像与题字由 OpenAI 图像工具生成。','独立聆听版使用未压缩的合成母带，保留每首曲子的长度，在首尾加上淡入淡出。'])
    for filename,lines in [('曲目手记.txt',notes),('留影.m3u8',playlist)]:
        f=album/filename
        f.write_text('\n'.join(lines)+'\n',encoding='utf-8')
        assert f.read_text(encoding='utf-8').splitlines()==lines
        files.append(f)
    package=out/'留影-原声带-FLAC.zip'
    with zipfile.ZipFile(package,'w',zipfile.ZIP_STORED) as z:
        for path in files:z.write(path,path.relative_to(out).as_posix())
    with zipfile.ZipFile(package) as z:
        assert z.testzip() is None and len(z.namelist())==len(files)
        for path in files:
            assert hashlib.sha256(z.read(path.relative_to(out).as_posix())).digest()==hashlib.sha256(path.read_bytes()).digest()
    print('SOUNDTRACK_OK',len(files),round(seconds,3),'s',package.stat().st_size,'bytes')

if __name__=='__main__':run()
