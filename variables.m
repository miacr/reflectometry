%% Declare all universal variables here
incoh=13000-2*lenSample;
%=1;
reflected=1;
p=15;
if reflected == 1
    disp("Using Reflected Data")
    samples=samplesCH1;
    Isamples=IsamplesCH1;
    
    Qsamples=QsamplesCH1;
    type="REF";
    source="[Reflected/CH1]";
else
    disp("Using Direct Data")
    samples=samplesCH0;
    Isamples=IsamplesCH0;
    Qsamples=QsamplesCH0;    
    type="DIR";
    source="[Direct/CH0]";
end

% Sampling Variables
lenCode=1023;            % length of 1ms of CA code
coherent=1;              % Coherent Integration Time
codeFreq=1.023e6;        % 1.023 Mhz
wsFreq=16.368*1e6;
intFreq=0;%4.092*1e6;          % 0 MHz intermediate frequency

sampFreq=16.368*1e6*1/decimation;%4.092*1e6;      % 16.368 MHz sampling frequency
lenSample=round(0.001*sampFreq);
sampleSlide=-(0.001 - 1/wsFreq * decimation * lenSample)*(wsFreq/decimation);
step=lenSample;

% GPS Variables
numSV=32;

% Propagation Variables
lightSpeed=299792458;
wavelength=0.190293672798365;

% Acquisition Variables
maxDoppler=40000;
stepDoppler=1000;

dopplers=-maxDoppler:stepDoppler:maxDoppler;
[~,numDopplers]=size(-maxDoppler:stepDoppler:+maxDoppler);