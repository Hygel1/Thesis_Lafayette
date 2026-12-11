clear all
load("rel_points.mat");
f_s=50e3;
timeMinutes=5;
%numCycles=5000;
numCycles=timeMinutes*60*f_s;
T_s=1/f_s;
G_active=G_1_out;
%G_active=zeros(numCycles,1)+200;
D=ones(numCycles,1);
L_buck=10e-6;
R_dcr_L=84e-3; %internal coil resistance of inductor, based off coilcraft xal4040-103mec datasheet
C_in_buck=47e-6;
C_out_buck=47e-6;
R_load_buck=20;

V_pv=zeros(numCycles,1);
I_pv=zeros(numCycles,1);
I_pk=zeros(numCycles,1);
D_2=zeros(numCycles,1);
I_L_avg=zeros(numCycles,1);
V_out=zeros(numCycles,1);
I_buck_in=zeros(numCycles,1);
dcm_fault_inc=1;%***
V_pv(1)=4;
V_out(1)=1;
D(1)=.1;
D=D*.1;
for k=2:numCycles
%k
if k>15
    %D(k)=.1;
    D(k)=PO_MPPT(V_pv(k-1),I_pv(k-1));
    %D(k)=IncCond_MPPT(V_pv(k-1),I_pv(k-1));
else
    D(k)=.1;
end
%model converter
I_pv(k)=I_out_total(floor(G_active(k-1)),floor(V_pv(k-1)*100+1)); %find I_pv given last cycle's voltage and irradiance
I_pk(k)=(V_pv(k-1)-V_out(k-1))*D(k)/(L_buck*f_s); %find the predicted peak current of dcm cycle
D_2(k)=min(1-D(k),D(k)*(V_pv(k-1)-V_out(k-1))/V_out(k-1)); %find discharge cycle share (% of T_s) relative to charge cycle share
I_buck_in(k)=.5*I_pk(k)*D(k); %find buck input current (through switch)
I_L_avg(k)=.5*I_pk(k)*(D(k)+D_2(k)); %find total average current through buck (inductor current, including discharge)
V_out(k)=V_out(k-1)+(T_s/C_out_buck)*(I_L_avg(k)-V_out(k-1)/R_load_buck); %find buck output voltage
V_pv(k)=V_pv(k-1)+(T_s/C_in_buck)*(I_pv(k-1)-I_buck_in(k)); %find actual output voltage
    if D(k)+D_2(k)>=1
        DCM_fault(dcm_fault_inc)=k;
        dcm_fault_inc=dcm_fault_inc+1;
    end
%calculate losses for each step
P_sw(k)=.5*I_buck_in(k)*(V_pv(k)+.7)*8e-9*50e3;%switching power loss, 8ns switching time from datasheet, .7 used as diode forward voltage
P_fet_cond(k)=1.117*I_pk(k)^2*D(k)/3;%R_ds_on*I_pk^2/3, conductive mosfet losses
P_fet_gdrive(k)=.216e-9*2.8*50e3; %Q_g*V_drive*f_s, gate drive losses
P_L(k)=R_dcr_L*I_pk(k)^2*(1/3)*(T_s); %inductor winding losses, uses rms current
P_diode(k)=.7*I_pk(k)/2*D_2(k); %diode forward conduction losses, uses average diode current
%mcu loss - this really doesn't need to be calculated every time since it's
%all averaged constants, but I'm leaving it here to keep everything
%condensed for now
%IncCond
%P_mcu(k)=3.3*(515e-9*(104e-6-515e-9)*(100/2e6)*50e3/500);%Vdd*(I_sleep*(I_on-I_sleep)*t_on*f_sample, assuming 100 clocks per update

P_total_consumption(k)=P_sw(k)+P_fet_cond(k)+P_fet_gdrive(k)+P_L(k)+P_diode(k);
%outputted power from solar cell
P_pv(k)=V_pv(k)*I_pv(k);

end
%P&O MCU Usage
%MCU power calc: Vdd*(I_sleep*(I_on-I_sleep)*t_on*f_sample
E_sweep_total_pow_po=3.3*(515e-9+(104e-6-515e-9)*(100/2e6)*50e3/500)*(18*500);
E_perturb_total_pow_po=3.3*(515e-9+(104e-6-515e-9)*(100/2e6)*50e3/500)*500;
P_MCU_po=3.3*(515e-9)+(1/5)*E_perturb_total_pow_po+(1/60)*E_sweep_total_pow_po;
E_mcu_total=P_MCU_po*(numCycles/f_s);

%IncCond MCU Usage
%E_mcu_total=(numCycles/f_s)*((100/2e6)*(f_s)*(104e-6-515e-9)+515e-9)*3.3;

E_consumption_total=E_mcu_total; %start with uniform MCU current, then add the rest
E_production_total=0;
for q=1:k %sum all power consumption and production
    E_consumption_total=E_consumption_total+P_total_consumption(q)*T_s;
    E_production_total=E_production_total+P_pv(q)*T_s;
end
%subplot output
figure(1);
subplot(2,2,1)
plot(1:numCycles,D)
title("d")
subplot(2,2,2)
plot(1:numCycles,V_out)
title("V out")
subplot(2,2,3)
plot(1:numCycles,I_pv)
title("I pv")
subplot(2,2,4)
plot(1:numCycles,V_pv)
title("V pv");