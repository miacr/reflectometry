% File: Spaceplot
% Purpose: For a given dataset, plots in 2D view of the GPS satellites
% about WS1 during acquisition. The acquired satellites are labelled.
% Inputs
%      - data: The experiment being plotted
% Outputs
%      - a 3D spaceplot in a popup window.
%% Dataset Parameters
% Almanac Source: https://www.navcen.uscg.gov/archives
sampleTime= 1;
data="Sea";
if data=="November"
    % Positioning Files
    ws1Tle='mission_20241120_ws1_Nov/ws1.tle.txt';
    almanac =semread('mission_20241120_ws1_Nov/al324.txt');

    % Time [2024-11-20T00:52:03]
    startTime = datetime(2024, 11, 20, 00, 52, 03);
    endTime   = datetime(2024, 11, 20, 00, 52, 16);

    % Acquired
    ch0=[];
    ch1=[];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);

elseif data=="January"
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
    ch1=[5     7     8     9    12    13    14    15    16    18    20    22    23    24    30];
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

    ws1Tle='mission_20250416T195200_ws1_Ukraine/ws1.tle.txt';
    % Almanac is from 16-Apr-2025 
    almanac = semread('mission_20250416T195200_ws1_Ukraine/104.al3.txt')

    % Acquired
    ch0=[3 4];
    ch1=[6];
    all=unique([ch0 ch1]);
    both=intersect(ch0, ch1);
    ch0only=setxor(ch0, both);
    ch1only=setxor(ch1, both);
else
    disp("No valid dataset provided.")
end

% Make group
seen=length(all);
group=cell(1,seen);
for i=1:1:seen
    sat=all(i);
    if ismember(sat, both)
        group(1,i)={'Both'};
    elseif ismember(sat, ch0only)
        group(1,i)={'Direct'};     
    else 
        group(1,i)={'Reflect'};
    end
end
group=categorical(group);

%% WS1 Position
tleStruct = tleread(ws1Tle);
[r,v] = propagateOrbit(startTime,tleStruct); % WS1 location in ECI
[r_ecef,v_ecef,a_ecef] = eci2ecef(startTime,r,v); % Convert to ECEF
wsPos = ecef2lla(r_ecef'); % Convert to geodectic
wsPos

%% Sky Plot
sc = satelliteScenario(startTime,endTime,sampleTime);
[satPos,satVel,satID] = gnssconstellation(startTime,almanac,GNSSFileType="SEM");

wgs84 = wgs84Ellipsoid('kilometers');
[numSats, ~] = size(satID); % Some will not include 20 (either 31 or 32)
az=zeros(numSats, 1);
elev=zeros(numSats, 1);
slantRange=zeros(numSats, 1);
%% Regular
%{
for i=1:1:32
    sat = i;
    sID = sat;
    if sat > 20
        sat = sat - 1;
    end
    [a, e, s] = ecef2aer(satPos(sat, 1),satPos(sat, 2),satPos(sat, 3),wsPos(1),wsPos(2),wsPos(3), wgs84);
    if (e > 0)
        az(i,1) = a;
        elev(i,1) = e;
        slantRange(i,1) = sID;
    end
end
%}

%% Ukraine
group=cell(numSats,1);
for i=1:1:numSats
    group(i,1)={'Neither'}; 
end

for i=1:1:numSats
    sat = i;
    sID = sat;

    % Need to reduce sat ID by 1 if 20 isn't included
    if numSats < 32
        if sID > 20
            sID = sID - 1;
        end
    end
    
    % Gets coods
    [a, e, s] = ecef2aer(satPos(sID, 1),satPos(sID, 2),satPos(sID, 3),wsPos(1),wsPos(2),wsPos(3), wgs84);
    if (e > 0)
        az(i,1) = a;
        elev(i,1) = e;
        slantRange(i,1) = sat;
        if ismember(sat, both)
            group(i,1)={'Both'};
        elseif ismember(sat, ch0only)
            group(i,1)={'Direct'};    
        elseif ismember(sat, ch1only)
            group(i,1)={'Reflect'};    
        else 
            group(i,1)={'Neither'};
        end
    end
end
group=categorical(group);

skyplot(az, elev, slantRange, GroupData=group,MaskElevation=0);
title(data)
legend;
