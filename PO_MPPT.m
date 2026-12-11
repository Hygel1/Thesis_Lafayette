function D_ret=PO_MPPT(V_pv_curr,I_pv_curr)
%inSweep defined by buck model because it can see increment counters (one level higher)
persistent V_prev P_prev D_prev;
persistent  P_sw_max D_sw_max incNum sweepInc;
D_ret=D_prev;
updateFreq=50e3*5;
d_inc=5e-3; %duty cycle step size
d_max=.9; %max duty cycle 90%
d_min=.01; %min duty cycle 1%
if isempty(V_prev) %set inits on first pass
    V_prev=3.5789;
    P_prev=.0185*3.5789;%init from test
    D_prev=.2;
    incNum=0;
    sweepInc=0;
end
incNum=incNum+1;
if mod(incNum,50e3*60)==0 %on increment multiples of 1k, start sweep
 sweepInc=1; %trips else of upcoming big conditional
end
%set current power and delta values
P_curr=V_pv_curr*I_pv_curr;
dP=P_curr-P_prev;
dV=V_pv_curr-V_prev;
if sweepInc==0&&mod(incNum,updateFreq)==0 %if not in sweep, perturb every 5s
    if dP>0
        if dV>0
            D_ret=D_prev-d_inc;
        else
            D_ret=D_prev+d_inc;
        end
    elseif dP<0
        if dV>0
            D_ret=D_prev+d_inc;
        else
            D_ret=D_prev-d_inc;
        end
    else
        D_ret=D_prev+d_inc;
    end
elseif sweepInc>0&&mod(incNum,500)==0 %do full sweep (.05<D<.9)
    incMarker=1;
    if(sweepInc==1) %on first pass of sweep, init
        P_sw_max=0;
        D_sw_max=.05;
        D_ret=.05; %set initial D to start sweep
        sweepInc=2;
    else %must run for a cycle to init D value
        if P_curr>P_sw_max %update max values if a new max was found
            D_sw_max=D_prev;
            P_sw_max=P_curr;
        end
        D_ret=D_prev+d_inc; %after power max check, increment D value
        if D_ret>d_max %if finished with sweep, set D to D_sw_max and break out of sweep
            D_ret=D_sw_max;
            sweepInc=0;%exit sweep condition
        else
            sweepInc=sweepInc+1;
        end
    end %end if else
else
    D_ret=D_prev;
end
%end with output D value and update prev values
D_ret=max(d_min,min(d_max,D_ret));
V_prev=V_pv_curr;
P_prev=P_curr;
D_prev=D_ret;
end %end function