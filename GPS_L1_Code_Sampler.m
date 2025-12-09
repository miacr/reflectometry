% Description
% This script contains the 32 C/A codes for GPS L1 
%  variables include:
%   - CA_x = the xth C/A code, size 1,023 chips
%   - CAs  = an array containing all C/A codes, 32 entries
%   - fft_x = the fft of the xth C/A code
%   - ffts  = an array containing the ffts of all the C/A codes, 32 entries

% Run variables file
if exist('lenSample', 'var') ~= 1 
    variables
end

% Taps for G2 to determine output
taps = [2, 6
        3, 7
        4, 8
        5, 9
        1, 9
        2, 10
        1, 8
        2, 9
        3, 10
        2, 3
        3, 4
        5, 6
        6, 7
        7, 8
        8, 9
        9, 10
        1, 4
        2, 5
        3, 6
        4, 7
        5, 8
        6, 9
        1, 3
        4, 6
        5, 7
        6, 8
        7, 9
        8, 10
        1, 6
        2, 7
        3, 8
        4, 9];

% Initial binary states for each satellite (row 1 for SV1 and so on)
% This was generated from CA_initial_state.py
initial_states = [1,1,0,0,1,0,0,0,0,0
                  1,1,1,0,0,1,0,0,0,0
                  1,1,1,1,0,0,1,0,0,0
                  1,1,1,1,1,0,0,1,0,0
                  1,0,0,1,0,1,1,0,1,1
                  1,1,0,0,1,0,1,1,0,1
                  1,0,0,1,0,1,1,0,0,1
                  1,1,0,0,1,0,1,1,0,0
                  1,1,1,0,0,1,0,1,1,0
                  1,1,0,1,0,0,0,1,0,0
                  1,1,1,0,1,0,0,0,1,0
                  1,1,1,1,1,0,1,0,0,0
                  1,1,1,1,1,1,0,1,0,0
                  1,1,1,1,1,1,1,0,1,0
                  1,1,1,1,1,1,1,1,0,1
                  1,1,1,1,1,1,1,1,1,0
                  1,0,0,1,1,0,1,1,1,0
                  1,1,0,0,1,1,0,1,1,1
                  1,1,1,0,0,1,1,0,1,1
                  1,1,1,1,0,0,1,1,0,1
                  1,1,1,1,1,0,0,1,1,0
                  1,1,1,1,1,1,0,0,1,1
                  1,0,0,0,1,1,0,0,1,1 
                  1,1,1,1,0,0,0,1,1,0
                  1,1,1,1,1,0,0,0,1,1
                  1,1,1,1,1,1,0,0,0,1
                  1,1,1,1,1,1,1,0,0,0
                  1,1,1,1,1,1,1,1,0,0
                  1,0,0,1,0,1,0,1,1,1
                  1,1,0,0,1,0,1,0,1,1
                  1,1,1,0,0,1,0,1,0,1
                  1,1,1,1,0,0,1,0,1,0];

% Code generation

% Initiate C/A Code Matrix
CAs=ones(32,lenCode);

% For every entry past the first one in the CA codes
for sv=1:1:numSV
    % For each code entry
    G1=ones(1,10);
    G2=ones(1,10);
    for index=1:1:lenCode
        % ~~G1~~    
        CAs(sv,index)=mod(G2(1,taps(sv,1))+G2(1,taps(sv,2))+G1(1,10),2); % Solve for CA_i[j]
        nextG1=mod(G1(1,3)+G1(1,10),2);   % calculate x1 for prev state
        for k=10:-1:2                     % LFSR shifts into new state
            G1(1,k)=G1(1,k-1);
        end
        G1(1,1)=nextG1;                   % set x1 as func of prev state
        
        % ~~G2~~ 
        nextG2=mod(G2(1,2)+G2(1,3)+G2(1,6)+G2(1,8)+G2(1,9)+G2(1,10),2);
        for k=10:-1:2
            G2(1,k)=G2(1,k-1);
        end  
        G2(1,1)=nextG2;
    end
end

% CA verify
% Verification that the first 10 bits are as expected to validate the algo
fail=0;
for sv=1:1:numSV
    for index=1:1:10
        if CAs(sv,index) ~= initial_states(sv,index)
            disp(sv+" --> Failed!");
            fail=1;
            break
        end
    end
end

if fail==0
    disp('All Tests Passed for the first 10 digits.')
else
    disp('The above tests failed.')
end

% Turn 0s to -1s
CAs(CAs==0) = -1;

% Upsampling
CAsampled=zeros(numSV,lenSample);
code_time = 0;
code_time_inc=codeFreq/sampFreq;
for s=1:1:lenSample
    index = floor(code_time);
    CAsampled(:,s) = CAs(:,index+1); 
    code_time = code_time+code_time_inc;
end

% FFT generation of C/A codes
CAffts=zeros(numSV,lenSample);
for sv=1:1:numSV
    CAffts(sv,:)=conj(fft(CAsampled(sv,:)));
end