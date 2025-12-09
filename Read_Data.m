% File: Read_Data
% Purpose: Reads in ch0/ch1 files for a specific dataset. 
% It assumes the datasets are in the workspace, in their folders containing the ch1/ch0.
% Input
%    - dataset
% Output
%    - samplesCH0
%    - samplesCH1
%% Data Structure
dataset="November";
% January
if dataset=="January"
    fid0 = fopen('mission_20250128_ws1_jan/ch0.c8', 'r');
    fid1 = fopen('mission_20250128_ws1_jan2/ch1.c8', 'r');
    matrixSize=104462000;
    decimation=4;
elseif dataset=="November"
    fid0 = fopen('mission_20241120_ws1/ch0.c8', 'r');
    fid1 = fopen('mission_20241120_ws1/ch1.c8', 'r');
    matrixSize=59472000;
    decimation=7;
elseif dataset=="Sea"
    % Rough Sea Data
    fid0 = fopen('mission_20250417T060759_ws1_Sea/ch0.c8', 'r');
    fid1 = fopen('mission_20250417T060759_ws1_Sea/ch1.c8', 'r');
    matrixSize=59664000;
    decimation=7;
elseif dataset=="Ice"
    % Ice Data
    fid0 = fopen('mission_20250417T150039_ws1_Ice/ch0.c8', 'r');
    fid1 = fopen('mission_20250417T150039_ws1_Ice/ch1.c8', 'r');
    matrixSize=59376000;
    decimation=7;
elseif dataset=="Ukraine"
    % Ice Data
    fid0 = fopen('mission_20250416T195200_ws1_Ukraine/ch0.c8', 'r');
    fid1 = fopen('mission_20250416T195200_ws1_Ukraine/ch1.c8', 'r');
    matrixSize=59640000;
    decimation=7;    
else
    disp("No valid dataset provided.")
end

%% Read in the data
samplesCH0=zeros(1,matrixSize);
samplesCH1=zeros(1,matrixSize);

for b=1:1:matrixSize 
    % CH0
    fseek(fid0,b-1,'bof');
    [n,~]=fread(fid0,1,'bit8','b');
    samplesCH0(b)=n(1);

    %CH1
    fseek(fid1,b-1,'bof');
    [n,count]=fread(fid1,1,'bit8','b');
    samplesCH1(b)=n(1);
end
fclose(fid0);
fclose(fid1);

% Reformat the read in data
Reformat_Data