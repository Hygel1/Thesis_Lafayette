load('rel_points.mat');
G_arr=1:200;
V_cell=0:.01:10;%sweep across voltage values to determine current curve
I_0_ref=double(sol.I_0);
I_sh=zeros(length(G_arr),length(V_cell));
I_D=zeros(length(G_arr),length(V_cell));
I_out_total=zeros(length(G_arr),length(V_cell)); %init (irradiance index, voltage index)
for i=1:length(G_arr) %sweep irradiance values
    I_ph(i)=(G_arr(i)/1000)*(I_sc_ref+alpha_isc*((T_c)-(25+271)));
    R_sh(i)=R_sh_ref*(G_ref/G_arr(i));
    for k=1:length(V_cell) %sweep voltage values at i irradiance value
        % I_D(i,k)=I_0_ref*(exp((V_cell(k)+I_out_total(i,k)*R_s_ref)/(N*n*V_T))-1);
        % I_sh(i,k)=(V_cell(k)+I_out_total(i,k)*R_s_ref)/(R_sh(i));
        % I_out_total(i,k)=I_ph(i)-I_D(i,k)-I_sh(i,k);

        f=@(I) I_ph(i)-I_0_ref*(exp((V_cell(k)+I*R_s_ref)/(N*n*V_T))-1)-(V_cell(k)+I*R_s_ref)/R_sh(i)-I;

       I_out_total(i,k)=fzero(f,I_ph(i));

       V_diode=V_cell(k)+I_out_total(i,k)*R_s_ref;
       I_D(i,k)=I_0_ref*(exp(V_diode/(N*n*V_T))-1);
       I_sh(i,k)=V_diode/R_sh(i);
    end
end
P_out=zeros(length(G_arr),length(V_cell));
for i=1:length(G_arr) %gather power data
    for k=1:length(V_cell)
        P_out(i,k)=I_out_total(i,k)*V_cell(k);
    end
end
mesh(V_cell(1:length(V_cell)),G_arr(1:length(G_arr)),I_out_total);
xlabel('Voltage (V)');
ylabel('Irradiance (W/m^2)');
zlabel("Current (I)");
%current curve
%hold on;
%mesh(V_cell(1:length(V_cell)),G_arr(1:length(G_arr)),P_out); %power curve