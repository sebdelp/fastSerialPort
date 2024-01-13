clearvars
close all
clc


% Display available ports
fprintf('Available ports : \n');
s=FastSerialPort();
disp(s.GetPortNames());

% Set object properties
s.PortName="COM5"; s.BaudRate=115200; s.DataBits=8;
s.ReadTimeout=500;s.DtrEnable=true;

% Alternatively, we can create a COM port
s=FastSerialPort("PortName","COM5","BaudRate",115200,"DataBits",8,"ReadTimeout",500,"DtrEnable",true);

% Open the port
s.Open();

% Wait for the Arduino boot message (cf provided Arduino sketch)
s.WaitForData(13,5000);
s.BytesToRead
fprintf('Received : %i bytes\n',s.BytesToRead);

% Read data as a char array
[data,nbRead]=s.ReadCharArray(13);
fprintf('Received data: %s\n',data);

% Write some random byte array
data=uint8(randi(100,1,13));
s.WriteArray(data,0,13);

% Read the data
s.WaitForData(13,100);
[data2,nbRead]=s.ReadByteArray(13);

% Write a single byte
s.WriteByte(152)

% Read a single byte
s.WaitForData(1);
a=s.ReadByte();

% Write a single char
s.WriteChar('A')
s.WaitForData(1);
a=s.ReadChar();

str='qlsdkj'
s.WriteArray(string(str),0,length(str))
s.WaitForData(length(str));
str2=s.ReadExisting()

str="qlsdkj"+ s.NewLine;
s.WriteArray(string(str),0,strlength(str))
s.WaitForData(strlength(str));
str=s.ReadLine()

str="Good Morning";
s.WriteArray(string(str),0,strlength(str))
s.WaitForData(strlength(str));
str=s.ReadTo("Morning")

s.DiscardInBuffer()
s.BytesToRead
s.WriteLine('Hello')
pause(1)
s.BytesToRead
s.WriteString("Hello")

s.DiscardInBuffer;
s.DiscardOutBuffer;
pause(0.1)

s.WriteByte(5);
s.WaitForData(1);
a=s.ReadByte();


s.DiscardInBuffer;
s.DiscardOutBuffer;
pause(0.1)
s.WriteChar('a');
s.WaitForData(1);
a=s.ReadChar();

data=uint8([1 2 58])
s.WriteArray(data,0,3);
s.Close()
