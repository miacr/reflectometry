% File: DDM_Generator_Both_Channels
% Method: 
%        - Read in IF samples
%        - Put desired incoh period in variables file
%        - Use DDM_Generator if you want to process a single channel
% Inputs: 
%      - variables loaded in from variables.m
%      - CA code FFTs loaded in from GPS_L1_Code_Sampler.m
%      - Data from Read_CH_File.m
% Outputs:
%      - Plots will appear in popup windows
%      - Plots will be saved in the workspace folder
%% Generate and load in data if not already in the workspace

% Load local codes if required
if exist('CAffts', 'var') ~= 1 % Generate file to workspace - too large to save
    disp("--> Generating Local Codes")
    GPS_L1_Code_Sampler
end

% Load stored data if required
if exist('samples','var') ~= 1 
    disp("--> Loading in IF Data")
    read_raw_if
end

% Prettier Plots
set(0,'defaultFigureColor',[1 1 1]) 
set(0, 'DefaultAxesFontName', 'Times New Roman'); 
set(0, 'DefaultTextFontName', 'Times New Roman'); 

% Run this last to ensure no variables are overwritten by the above
variables



%% Reflected 

disp("Using Reflected Data")
samples=samplesCH1;
Isamples=IsamplesCH1;
Qsamples=QsamplesCH1;
type="REF";
source="[Reflected/CH1]";

disp("--> Taking Looks over the following PRNs")
fftw('planner','measure');
mean_sum = 0;

% Loop over all satellites 1-32
%for PRN=1:1:32
for PRN=1:1:numSV
%for PRN=p:p:p
    % Print out PRN for progress updates in terminal
    PRN

    % Initialise a DDM matrix the size of (# dopplers x sample length)p
    DDM=zeros(numDopplers, lenSample);
    
    % Doppler loop
    for d=1:1:numDopplers
        dopp=dopplers(d);
        % Set up theta array
        theta=zeros(1,lenSample);
        inc=2*pi*(intFreq+dopp)/sampFreq;
        for i=2:1:lenSample
            val=theta(i-1)+inc;
            % Restrain the value to -π < theta < π
            if val > pi
                val = val - 2*pi;
            elseif val < -pi
                val = val + 2*pi;
            end
            theta(1,i)=val;
        end
        
        % Counters number of delays in the loop
        msCount=0;
    
        % Incoherent Summation loop
        for s=1:lenSample:incoh*lenSample
            % IQ/IQ/IQ/IQ
            I=Isamples(s:s+lenSample-1).*cos(theta)-Qsamples(s:s+lenSample-1).*sin(theta);
            Q=Isamples(s:s+lenSample-1).*sin(theta)+Qsamples(s:s+lenSample-1).*cos(theta);
            
            X=fft(I+1j*Q);  % Transform into FFT
            Y=X.*CAffts(PRN,:); % Cross Correlate
            y=ifft(Y);
        
            % Add sample together
            y=abs(y).^2;
       
            shift=round(sampleSlide*msCount-dopp*wavelength*msCount*lenSample/lightSpeed);
            y=circshift(y,shift);
            msCount=msCount+1; 
    
            % Add result of the ms look to the total
            DDM(d,:)=DDM(d,:)+y;    
        end
    end
    m = trimmean(DDM, 5, "all");
    mean_sum = mean_sum + m;

    % Prints out an individual DDM per loop
   figure(PRN)
   
   % 2D DDM
   %imagesc(linspace(1,lenCode,lenSample),-maxDoppler:stepDoppler:maxDoppler,DDM);
  % colorbar;
  
   % 3D DDM
   mesh(linspace(1,lenCode,lenSample),-maxDoppler:stepDoppler:maxDoppler,DDM);
   xlabel('Delay (Code Phase)');    
   ylabel('Doppler (kHz)');

   % Save Plot
   str = sprintf("PRN %d from %dms %s",PRN,incoh,source);
   title(str)
   png_title=sprintf("%s_Nov_13s_%d",type,PRN);
   saveas(gcf,png_title)
   
end

avg_mean 
disp("--> Finished reflected")

%% Direct
% Loop over all satellites 1-32

reflected=0;
disp("Using Direct Data")
samples=samplesCH0;
Isamples=IsamplesCH0;
Qsamples=QsamplesCH0;    
type="DIR";
source="[Direct/CH0]";

%for PRN=1:1:32
for PRN=1:1:numSV
%for PRN=p:p:p
    % Print out PRN for progress updates in terminal
    PRN

    % Initialise a DDM matrix the size of (# dopplers x sample length)p
    DDM=zeros(numDopplers, lenSample);
    
    % Doppler loop
    for d=1:1:numDopplers
        dopp=dopplers(d);
        % Set up theta array
        theta=zeros(1,lenSample);
        inc=2*pi*(intFreq+dopp)/sampFreq;
        for i=2:1:lenSample
            val=theta(i-1)+inc;
            % Restrain the value to -π < theta < π
            if val > pi
                val = val - 2*pi;
            elseif val < -pi
                val = val + 2*pi;
            end
            theta(1,i)=val;
        end
        
        % Counters number of delays in the loop
        msCount=0;
    
        % Incoherent Summation loop
        for s=1:lenSample:incoh*lenSample
            % IQ/IQ/IQ/IQ
            I=Isamples(s:s+lenSample-1).*cos(theta)-Qsamples(s:s+lenSample-1).*sin(theta);
            Q=Isamples(s:s+lenSample-1).*sin(theta)+Qsamples(s:s+lenSample-1).*cos(theta);
            
            X=fft(I+1j*Q);  % Transform into FFT
            Y=X.*CAffts(PRN,:); % Cross Correlate
            y=ifft(Y);
        
            % Add sample together
            y=abs(y).^2;
       
            shift=round(sampleSlide*msCount-dopp*wavelength*msCount*lenSample/lightSpeed);
            y=circshift(y,shift);
            msCount=msCount+1; 
    
            % Add result of the ms look to the total
            DDM(d,:)=DDM(d,:)+y;    
        end
    end
    m = trimmean(DDM, 5, "all");
    mean_sum = mean_sum + m;

    % Prints out an individual DDM per loop
   figure(PRN)
   
   % 2D DDM
   %imagesc(linspace(1,lenCode,lenSample),-maxDoppler:stepDoppler:maxDoppler,DDM);
   % colorbar;
   
  % 3D DDM
   mesh(linspace(1,lenCode,lenSample),-maxDoppler:stepDoppler:maxDoppler,DDM);
   xlabel('Delay (Code Phase)');    
   ylabel('Doppler (kHz)');

   % Save Plot
   str = sprintf("PRN %d from %dms %s",PRN,incoh,source);
   title(str)
   png_title=sprintf("%s_Nov_13s_%d",type,PRN);
   saveas(gcf,png_title)
   
end

avg_mean = mean_sum / 32
disp("--> Finished direct")