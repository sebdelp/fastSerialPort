clearvars
close all
clc

% Test arduino communication speed
% 115200   230400 460800
s=FastSerialPort;
s.BaudRate=115200;
s.DataBits=8;
s.ReadTimeout=500;
s.DtrEnable=true; % Force arduino recet
s.RtsEnable=true; % Force arduino recet
s.PortName="COM8";
% s.Open();
% s.Close()
s.Open();
s.BreakState=false;
s.WaitForDataIn(13);
% Read welcome message
data=s.ReadTo('Arduino');
s.WaitForDataIn(6);

[data,nbRead]=s.ReadByteArray(6);
data=['Arduino' data];

fprintf('Message : %s\n',data)

pause(2)
Nmax=200;Niter=10;packetSize=4;
duration=NaN(1,Niter);
rate=NaN(1,Niter);

buffer=s.CreateByteBuffer(packetSize);

nbError=zeros(1,Niter);
for i=1:Niter
    fprintf('%i/%i\n',i,Niter);
    tic
    for j=1:Nmax
        data=randi(255,1,packetSize);
        
%         s.write(typecast(data,'uint8'),'uint8');
        s.WriteArray(data,0,packetSize);
        s.WaitForDataIn(packetSize);
        data2=s.ReadByteArray(packetSize,buffer);
        if any(data~=data2)
            nbError(i)=nbError(i)+1;
        end
    end
    duration(i)=toc;
    rate(i)=Nmax*packetSize/duration(i);
end


s.Close();
delete(s);


fprintf('NbErrors:%i\n',sum(nbError));
fprintf('Rate : %i\n',round(mean(rate)));





function s=openAruino(port,baudRate)
ended=false;
fprintf('Trying to connect to arduino\n');
while ~ended
    s=serialport(port,baudRate);
    % Wait arduino to answer
    tic;
    while (s.NumBytesAvailable<13) && toc<3
    end
    
    if s.NumBytesAvailable>=13
        data=char(s.read(13,'uint8'));
        ended=strcmp(data,"Arduino Ready");
    else
        fprintf('Connection failed, retry');
    end
end
fprintf('Connected to arduino\n');
end
