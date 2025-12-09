Files:
Files to Call/Adjust
- Read_Data
Reads in the CH0/CH1 samples into the workspace. Assumes the files are in their experiment folders in the workspace.
- Variables 
Loads in environment variables. 
- DDM_Generator
Produces DDMs from either the reflected or direct samples (specified in variables)
- DDM_Generator_Both_Channels
Produces DDMs from both channels
- Plot_Skyplot
Produces a 2D skyplot
- Plot_Spaceplots
Produces a 3D spaceplot
- Direct_Doppler_Prediction
Calculates the expected direct signal doppler
- Reflect_Doppler_Prediction
Calculates the expected reflected signal doppler
Support Files:
 - GPS_L1_Code_Sampler
Produces the ffts of the GPS L1 codes sampled at the sampling frequency of the experiment. This will be called by the DDM Generator files if required.
- Reformat_Data
Reformats the data just by separating out the I & Q channels for processing later. It will be called by Read_Data.