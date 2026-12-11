clear all

numCycles=5*60*50e3;
G_1=zeros(numCycles,1);
for i=1:5
    randNum=rand(1)*200;
    for q=1:numCycles/5 %numCycles/5
        G_1((i-1)*numCycles/5+q)=randNum;
    end
end
f_cutoff=10/numCycles;
[b,a]=butter(1,f_cutoff);
G_1_out=filtfilt(b,a,G_1);
figure(1);
plot(1:numCycles, G_1_out);