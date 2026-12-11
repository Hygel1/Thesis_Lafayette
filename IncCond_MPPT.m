%MPPT Incremental conductance function start here
function D_ret=IncCond_MPPT(V_pv_curr,I_pv_curr)

persistent V_prev P_prev D_prev M I_prev d_inc d_max d_min incNum
D_ret=0;
if isempty(V_prev)
    d_inc=5e-3;
    V_prev=3.5789;
    P_prev=.0185*3.5789;%init from test
    D_prev=.2;
    d_max=.9;
    d_min=.05;
    incNum=1;
end
P_curr=V_pv_curr*I_pv_curr;
dV=V_pv_curr-V_prev;
dP=P_prev-P_prev;
dI=I_pv_curr-I_prev;
M=1;
if mod(incNum,500)==0
    if M<5e-3
        D_ret=D_prev;
    else
        if dV==0
            if dI==0
                D_ret=D_prev;
            elseif dI>0
                D_ret=D_prev-M*d_inc;
            else
                D_ret+D_prev+M*d_inc;
            end
        else
            if dI/dV==-I_pv_curr*V_pv_curr
                D_ret=D_prev;
            elseif dI/dV>-I_pv_curr/V_pv_curr
                D_ret=D_prev-M*d_inc;
            else
                D_ret=D_prev+M*d_inc;
            end
        end
    end
end
if D_ret>=d_max || D_ret<=d_min
    D_ret=D_prev;
end
incNum=incNum+1;
D_prev=D_ret;
V_prev=V_pv_curr;
I_prev=I_pv_curr;
P_prev=P_curr;
end %incCond function end