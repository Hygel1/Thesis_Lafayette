%solve for reference solar profile values at reference currents R_s=R_series, R_sh=R_shunt
%values will be used to determine actual R_sh adn R_s values based on I_pv
load rel_points.mat;

syms I_ph I_0 R_s R_sh;
n=1;N=10;T_c=298.15;
a=n*N*k*T_c/q;

%short circuit condition
eq1=I_sc_ref==I_ph-I_0*(exp(I_sc_ref*R_s/a)-1)-I_sc_ref*R_s/R_sh;
%open circuit condition
eq2=0==I_ph-I_0*(exp(V_oc_ref/a)-1)-V_oc_ref/R_sh;
%mpp condition
eq3=I_mpp_ref==I_ph-I_0*(exp((V_mpp_ref+I_mpp_ref*R_s)/a)-1)-(V_mpp_ref+I_mpp_ref*R_s)/R_sh;
%mpp deriv function
A=(I_0/a)*exp((V_mpp_ref+I_mpp_ref*R_s)/a)+1/R_sh;
eq4=A/(1+R_s*A)==I_mpp_ref/V_mpp_ref;

sol=vpasolve([eq1 eq2 eq3 eq4],[I_ph I_0 R_s R_sh],[I_sc_ref,3e-13,3.16,2.2e3]);%,[0 Inf; 0 Inf; 0 Inf; 0 Inf]);
%initial values provided to help with convergence
%3e-13 value determined by previous iteration which did not converge
%properly
%solve mpp and oc system of equations using ref values by hand to determine
%approximate values for R_s and R_sh since I_0 can be cancelled such that
%these are the only two remaining values

% I_ph_sol=double(sol.I_ph);
% I_0_sol=double(sol.I_0);
% R_s_sol=double(sol.R_s);
% R_sh_sol=double(sol.R_sh);
clear opts eq1 eq2 eq3 eq4 a