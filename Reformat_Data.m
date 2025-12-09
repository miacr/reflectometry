% File: Read_Data
% Purpose: Reformats the read in data
% Input
%    - dataset
% Output
%    - IsamplesCH0 
%    - QsamplesCH0
%    - IsamplesCH1
%    - QsamplesCH1
%% Data Structure
dataset="November";

if dataset=="January"
    matrixSize=104462000;
    samplesCH0=jan_samplesCh0;
    samplesCH1=jan_samplesCh1;
    decimation=4;
elseif dataset=="November"
    matrixSize=59472000;
    samplesCH0=nov_samplesCh0;
    samplesCH1=nov_samplesCh1;    
    decimation=7;
elseif dataset=="Sea"
    matrixSize=59664000;
    samplesCH0=sea_samplesCh0;
    samplesCH1=sea_samplesCh1;  
    decimation=7;
elseif dataset=="Ice"
    matrixSize=59376000;
    samplesCH0=ice_samplesCh0;
    samplesCH1=ice_samplesCh1;  
    decimation=7;
elseif dataset=="Ukraine"
    matrixSize=59640000;
    samplesCH0=ukr_samplesCh0;
    samplesCH1=ukr_samplesCh1;  
    decimation=7;    
else
    disp("No valid dataset provided.")
end

%% Read in the data
IsamplesCH0=zeros(1,round(matrixSize/2));
IsamplesCH1=zeros(1,round(matrixSize/2));

QsamplesCH0=zeros(1,round(matrixSize/2));
QsamplesCH1=zeros(1,round(matrixSize/2));

I=1;
Q=1;
for b=1:1:matrixSize
    % Real
    if mod(b, 2) == 1
        IsamplesCH0(I)=samplesCH0(b);
        IsamplesCH1(I)=samplesCH1(b);
        I=I+1;
    else 
        QsamplesCH0(Q)=samplesCH0(b);
        QsamplesCH1(Q)=samplesCH1(b);
        Q=Q+1;
    end

end
