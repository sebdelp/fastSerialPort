clearvars
close all
clc

% Measure the execution time of

s=FastSerialPort("PortName","COM5","BaudRate",115200,"DataBits",8,"ReadTimeout",500,"DtrEnable",true);
s.Open();
s.WaitForData(13,1000);

bufferSize=2;
buffer=s.CreateCharBuffer(bufferSize);

% Parameter
n=10000;
% Create data

% Timing without buffer
duration=0;
rng(42)
tic;
for i=1:n
    % Write some data
    data=char('a'+(randi(26,1,bufferSize)-1));
    s.WriteByteArray(data,0,bufferSize);
    [data,nbRead]=s.ReadCharArray(bufferSize);
end
duration=toc;
fprintf('Without buffer: %f\n',duration);

% Timing with buffer
duration=0;
rng(42)
tic
for i=1:n
    % Write some data
    data=char('a'+(randi(26,1,bufferSize)-1));
    s.WriteByteArray(data,0,bufferSize);
    
    startTime=tic;
    [data,nbRead]=s.ReadCharArray(bufferSize,buffer);
end
duration=toc;

fprintf('With buffer: %f\n',duration);

s.Close();


