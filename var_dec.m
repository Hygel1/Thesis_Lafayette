%pv panel - Anysolar SM451K10L
n=1; %diode ideality factor, temp val
G_ref=1000; %W/m^2 given - datasheet, 1 sun
V_oc_ref=6.91;%V given - datasheet
I_sc_ref=186.9e-3;%A given - datasheet
V_mpp_ref=5.58;%V given - datasheet
I_mpp_ref=175.6e-3;%A given - datasheet
P_mpp_ref=I_mpp_ref*V_mpp_ref;%W similar value given on datasheet
beta_voc=-17.4e-3;%V/K - open circuit voltage temperature coefficient dV_oc/dT
beta_isc=.08e-3*10^4;%A/(m^2*K) - short circuit current temp. coefficient dI_sc/dT
T_c=271+25; %current temperature of cell [K], temporarily held ****

R_sh_ref=(V_mpp_ref+I_mpp_ref);
%R_sh=R_sh_ref*(G_ref/G_real); %iterate with other values

V_T=1.602e-23*T_c/1.602e-19; %thermal voltage for diode calcualtion
%probably just setting T_c constant

%I_D=I_0*(exp(V_D/(n*V_T))-1); %current lost to recombination (modeled as diode)
% V_D is cell voltage, after series resistance
%using V_d means that cell voltage must be found using current and
%impedance of rest of system, but standard method is self-referencing

%I_sh=V_D/R_sh; %current over shunt resistor

I_ph_ref=I_sc_ref; %tested in high irradiance conditions, losses are negligible and value is most accurate I could possibly obtain

alpha_isc=beta_isc*(.887*.672);
%datasheet given value is area dependent, cell dimensions are given but are
%likely slightly errored because cell dimensions would be slightly smaller
%than package dimensions, but pretty close

%I_ph=(G_input/1000)*(I_sc_ref+alpha_isc*(T_c-(25+271))); %photovoltaic current, dependent on current, temp, and irradiance
%photocurrent is largely proportional to irradiance, losses due to
%responsiveness of cell given temperature

%I_out_total=I_ph-I_D-I_sh; % need to iterate here to pull I_D and I_sh from one-step-back values



G_arr=1:200;

I_out_total(1,1)=0; %init
V_cell(1)=0:.01:5;%sweep across voltage values to determine current curve
for i=1:length(G_arr)
    I_ph(i)=(G_arr(i)/1000)*(I_sc_ref+alpha_isc*((T_c)-(25+271)));
    R_sh(i)=R_sh_ref*(G_ref/G_arr(i));
    for n=0:length(V_cell)
        I_D(i,n)=I_0*(exp((V_cell(n)+I_out_total(i)*R_series)/(n*V_T))-1);
        I_sh(i,n)=(V_cell(n)+I_out_total(i)*R_series)/(R_sh(i));
        I_out_total(i+1,n)=I_ph(i)-I_D(i,n)-I_sh(i,n);
    end
end
