clearvars
close all
clc

addpath('D:\seb\Cours\INSA\AUTO\MaquetteBallPlateAcrome\commonCode');

s=openArduino('COM6',1000000);

% Event listener
s.PinChangedCallback=@DataReceived3;
% el = addlistener(s.SerialPort,'DataReceived',@DataReceived);
pause(1)

% Declare an event
ok=false
fprintf('Writing\n');
tic
for i=1:10
    fprintf('%i\n',i);
    [X,Y,error,duration]=sendControlReadMeasurement(s,10,12);
    pause(2);
end
      ok=true
s.DataReceivedCallback=[];
    [X,Y,error,duration]=sendControlReadMeasurement(s,10,12);


function DataReceived3(sender,event)
fprintf('data received : \n');
sender
event
end