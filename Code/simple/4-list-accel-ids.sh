#!/bin/bash 

## get all the IDs from the accelerometer files and store as a list in a file
ls Data/derived/accel | grep -Eo '[0-9]+' > Data/derived/accel/pids-with-accel.txt
