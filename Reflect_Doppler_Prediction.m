% File: Reflect_Doppler_Prediction
% Purpose: Predict expected doppler from reflection
% Input
%    - data
% Output
%    - reflected doppler prediction of each seen satellite
%% Dataset Parameters
% Almanac Source: https://www.navcen.uscg.gov/archives

disp(['To use this file, please include this algorithm in your workspace:' ...
    'SpecularReflectionPoint.m available from https://github.com/santiagooz/GNSS-R_coverage_simulator/blob/master/SpecularReflectionPoint.m']);

data="Ukraine";
if data=="January"
    % Positioning Files
    ws1Tle='mission_20250128_ws1_Jan/ws1.tle';
    almanac =semread('mission_20250128_ws1_Jan/027.al3.txt');

    % Time
    startTime = datetime(2025, 1, 28, 14, 15, 9);
    endTime   = datetime(2025, 1, 28, 14, 15, 22);

    % Acquired
    ch0=[3     4     5     6     7     9    11    12    16    18    20    25    26    28    29    31    32];
    ch1=[3     4     5     6     7     9    11    12    16    18    20    28    29    31    32];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);

elseif data=="Sea"
    % Positioning Files
    ws1Tle='mission_20250417T060759_ws1_Sea/ws1.tle';
    almanac =semread('mission_20250417T060759_ws1_Sea/105.al3.txt');

    % Date
    startTime = datetime(2025, 4, 17, 06, 07, 59);
    endTime   = datetime(2025, 4, 17, 06, 08, 12);
    
    % Acquired
    ch0=[5     7     8     9    13    14    15    18    20    23    24    30];
    ch1=[5     6     7     8     9    12    13    14    15    16    18    20    22    23    24     29    30];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);

elseif data=="Ice"
    % Positioning Files
    ws1Tle='mission_20250417T150039_ws1_Ice/ws1.tle';
    almanac =semread('mission_20250417T150039_ws1_Ice/105.al3.txt');

    % Date
    startTime = datetime(2025, 4, 17, 15, 00, 39);
    endTime   = datetime(2025, 4, 17, 15, 00, 53);

    % Acquired
    ch0=[1     2     3     7     8    10    14    17    19    22     24    27    32];
    ch1=[3     7    10    13    15    17    19    22    24    27];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);

elseif data=="Ukraine"
    % Start time is 16-Apr-2025 19:52:00.
    startTime = datetime(2025, 4, 16, 19, 52, 00);
    endTime   = datetime(2025, 4, 16, 19, 52, 13);

    % Position Files
    ws1Tle='mission_20250416T195200_ws1_Ukraine/ws1.tle.txt';
    almanac = semread('mission_20250416T195200_ws1_Ukraine/104.al3.txt')

    % Acquired
    ch0=[3 4];
    ch1=[2 6 8 14];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);
else
    disp("No valid dataset provided.")
end
[~, seen]=size(all);

%% WS1 Position
tleStruct = tleread(ws1Tle);
[r,v] = propagateOrbit(startTime,tleStruct); % WS1 location in ECI
[r_ecef,vw,a_ecef] = eci2ecef(startTime,r,v); % Convert to ECEF

xw=r_ecef(1, 1);
yw=r_ecef(2, 1);
zw=r_ecef(3, 1);

%% GPS Positions

% Collection time and duration
sc = satelliteScenario(startTime,endTime,1);

% Return satellite positions (ECEF)
[satPos,satVel,satID] = gnssconstellation(startTime,almanac,GNSSFileType="SEM");

% Some almanacs will not have #21
[sizeAlmanac,~]=size(satID);
dopplerPrediction=zeros(seen, 2);
for i=1:1:seen
    % Sat
    sat = all(1,i);
    sID = sat;
    if sat > 20 && sizeAlmanac <= 31
        sID = sat-1;
    end

    % Get coordinates
    rGPS=[satPos(sID, 1), satPos(sID, 2), satPos(sID, 3)];
    rLEO=r_ecef;
    spec=SpecularReflectionPoint(rGPS,rLEO);
    
    dg =[spec(1)-satPos(sID,1)  spec(2)-satPos(sID,2)  spec(3)-satPos(sID,3)];
    dw=[xw-spec(1) yw-spec(2) zw-spec(3)];
    
    % Doppler towards specular point
    vg=satVel(sID,:);
    costhetag=dot(dg/norm(dg,2),vg/norm(vg,2));
    fd1=1/0.190293672798365 * norm(vg,2) * costhetag;

    % Doppler from specular point
    costhetaw=dot(dw/norm(dw,2),vw/norm(vw,2));
    fd=(fd1+1575.42e6)/(0.190293672798365*1575.42e6)*norm(vw,2)*costhetaw;

    % Store prediction
    dopplerPrediction(i,1) = sat;
    dopplerPrediction(i,2) = fd;    
end
dopplerPrediction
