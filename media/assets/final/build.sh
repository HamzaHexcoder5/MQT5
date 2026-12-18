#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
A=../clipA2.mp4
B=../clipB2.mp4
C=../clipC2.mp4

ffmpeg -y -loop 1 -framerate 30 -i s1.png -i ../live_edit/v1.wav -filter_complex "[0:v]scale=1920:1080,zoompan=z='min(zoom+0.0003,1.04)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.35,fade=t=out:st=5.65:d=0.35,format=yuv420p[v]" -map "[v]" -map 1:a -t 6.0 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg1.mp4 -loglevel error

ffmpeg -y -ss 0.5 -t 9.5 -i "$A" -i ../live_edit/v2.wav -filter_complex "[0:v]crop=1920:1000:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=8,fade=t=in:st=0:d=0.3,fade=t=out:st=7.9:d=0.3,format=yuv420p[v]" -map "[v]" -map 1:a -t 8.2 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg2.mp4 -loglevel error

ffmpeg -y -ss 1.0 -t 11 -i "$B" -i ../live_edit/v3.wav -filter_complex "[0:v]crop=1920:1000:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=8,fade=t=in:st=0:d=0.3,fade=t=out:st=7.8:d=0.3,format=yuv420p[v]" -map "[v]" -map 1:a -t 8.1 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg3.mp4 -loglevel error

ffmpeg -y -ss 1.0 -t 9 -i "$C" -i ../live_edit/v4.wav -filter_complex "[0:v]crop=1920:1000:0:0,scale=1920:1080,tpad=stop_mode=clone:stop_duration=8,fade=t=in:st=0:d=0.3,fade=t=out:st=5.9:d=0.3,format=yuv420p[v]" -map "[v]" -map 1:a -t 6.2 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg4.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s5.png -i ../live_edit/v5.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.00015,1.05)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.35,fade=t=out:st=19.1:d=0.4,format=yuv420p[v]" -map "[v]" -map 1:a -t 19.5 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg5.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s6.png -i ../live_edit/v6.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.0004,1.05)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=5.75:d=0.35,format=yuv420p[v]" -map "[v]" -map 1:a -t 6.1 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg6.mp4 -loglevel error

ffmpeg -y -loop 1 -framerate 30 -i s7.png -i ../live_edit/v7.wav -filter_complex "[0:v]zoompan=z='min(zoom+0.0003,1.04)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st=9.3:d=0.4,format=yuv420p[v]" -map "[v]" -map 1:a -t 9.7 -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k seg7.mp4 -loglevel error

printf "file 'seg1.mp4'\nfile 'seg2.mp4'\nfile 'seg3.mp4'\nfile 'seg4.mp4'\nfile 'seg5.mp4'\nfile 'seg6.mp4'\nfile 'seg7.mp4'\n" > list.txt
ffmpeg -y -f concat -safe 0 -i list.txt -c copy ../../delivery/RiskManagedGridEA_Demo.mp4 -loglevel error
echo built
