% File: Spaceplot
% Purpose: For a given dataset, plots in 3D view of WS1+the GPS satellites
% during acquisition. The acquired satellites are highlighted.
% Inputs
%      - data: The experiment being plotted
% Outputs
%      - a 3D spaceplot in a popup window.
%% Dataset Parameters
% Almanac Source: https://www.navcen.uscg.gov/archives
sampleTime= 1;

% Input
data="January";
if data=="January"
    % Positioning Files
    ws1Tle='mission_20250128_ws1_Jan/ws1.tle';
    almanac = 'mission_20250128_ws1_Jan/027.al3.txt';
    % Time
    %startTime = datetime(2025, 1, 28, 14, 15, 9);
    %endTime   = datetime(2025, 1, 28, 14, 15, 22);

    % This is when data was dumped
    startTime = datetime(2025, 1, 28, 14, 20, 39);
    endTime   = datetime(2025, 1, 28, 14, 20, 40);
    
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
    almanac ='mission_20250417T060759_ws1_Sea/105.al3.txt';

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
    startTime = datetime(2025, 4, 17, 15, 00, 39);
    endTime   = datetime(2025, 4, 17, 15, 00, 53);
    GPS = [1, 2, 7, 8, 10, 14, 17, 22, 24, 27, 32];
    RefOnly=[];
    almanac = semread('mission_20250417T060759_ws1/105.al3.txt');
elseif data=="Ukraine"
    startTime = datetime(2025, 4, 16, 19, 52, 00);
    endTime   = datetime(2025, 4, 16, 19, 52, 13);
    GPS = [15];
    RefOnly=[];
    almanac = 'mission_20250416T195200_ws1_Ukraine/104.al3.txt';
    ws1Tle='mission_20250416T195200_ws1_Ukraine/ws1.tle.txt';
else
    disp("No valid dataset provided.")
end
seen=length(all);

%% Sky Plot
sc = satelliteScenario(startTime,endTime,sampleTime);
ws1 = satellite(sc, ws1Tle,"Name","WS1",OrbitPropagator="numerical")
ws1.MarkerColor = "r";
ws1.LabelFontColor = "r";

sat = satellite(sc,almanac,"OrbitPropagator","gps")
for i=1:1:seen
    % Get the satellite index
    snum = all(i);

    % 20 doesn't exist
    if snum > 20
        snum = snum - 1
    end

    % Convert
    s = sat(snum);

    % Decide on colour
    if ismember(snum, all)
        s.MarkerColor = "m";
        s.LabelFontColor = "m";
    elseif ismember(snum, ch0only)
        s.MarkerColor = "r";
        s.LabelFontColor = "r";        
    elseif ismember(snum, ch1only)
        s.MarkerColor = "b";
        s.LabelFontColor = "b";  
    else
        s.MarkerColor = "w";
        s.LabelFontColor = "w";  
    end
end

play(sc,PlaybackSpeedMultiplier=40)