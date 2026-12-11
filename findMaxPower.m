%determine the voltage and current that deliver the maximum possible power
%from the test PV cell at teh given irradiance value in W/m^2
function [mppVoltage, mppCurrent]= findMaxPower(irradiance)
data=load("power_profile.mat"); %I_out_total(G,V), V_cell, G_arr
maxVoltageInd=1;
maxPowFound=data.I_out_total(irradiance,1)*data.V_cell(1); %init
for i=2:length(data.V_cell)
    if data.V_cell(i)*data.I_out_total(irradiance,i)>=maxPowFound
        maxPowFound=data.V_cell(i)*data.I_out_total(irradiance,i);
        maxVoltageInd=i;
    end %end for loop
mppVoltage=data.V_cell(maxVoltageInd);
mppCurrent=data.I_out_total(irradiance,i);
end %end function