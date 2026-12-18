#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
C1=../clip1_raw.mp4
C3=../clip3_raw.mp4

ffmpeg -y -loop 1 -framerate 30 -i s1.png -i v1.wav -filter_complex "[0:v]scale=1920:1080,zoompan=z='min(zoom+0.0004,1.05)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=5.6:d=0.35,format=yuv420p[v]" -map "[v]" -map 1:a -t 5.95 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg1.mp4 -loglevel error

ffmpeg -y -ss 0.5 -t 9 -i "$C1" -i v2.wav -filter_complex "[0:v]crop=1908:1030:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=10,zoompan=z='min(zoom+0.0003,1.06)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=7.8:d=0.3,format=yuv420p[v]" -map "[v]" -map 1:a -t 8.14 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg2.mp4 -loglevel error

ffmpeg -y -ss 15 -t 9.5 -i "$C1" -i v3.wav -filter_complex "[0:v]crop=1908:1030:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=10,zoompan=z='min(zoom+0.0003,1.06)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=7.7:d=0.35,format=yuv420p[v]" -map "[v]" -map 1:a -t 8.07 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg3.mp4 -loglevel error

ffmpeg -y -ss 3.5 -t 9.5 -i "$C3" -i v4.wav -filter_complex "[0:v]crop=1908:1030:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=10,zoompan=z='min(zoom+0.0004,1.07)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=5.8:d=0.3,format=yuv420p[v]" -map "[v]" -map 1:a -t 6.14 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg4.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s5.png -i v5.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.00018,1.07)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.35,fade=t=out:st=19.05:d=0.4,format=yuv420p[v]" -map "[v]" -map 1:a -t 19.41 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg5.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s6.png -i v6.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.0005,1.06)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=5.6:d=0.35,format=yuv420p[v]" -map "[v]" -map 1:a -t 5.96 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg6.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s7.png -i v7.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.0004,1.05)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=9.2:d=0.4,format=yuv420p[v]" -map "[v]" -map 1:a -t 9.66 -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k seg7.mp4 -loglevel error

printf "file 'seg1.mp4'\nfile 'seg2.mp4'\nfile 'seg3.mp4'\nfile 'seg4.mp4'\nfile 'seg5.mp4'\nfile 'seg6.mp4'\nfile 'seg7.mp4'\n" > list.txt
ffmpeg -y -f concat -safe 0 -i list.txt -c copy ../../delivery/RiskManagedGridEA_Demo.mp4 -loglevel error
echo done
