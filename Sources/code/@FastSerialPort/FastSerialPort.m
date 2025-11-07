% This class is a wrapper for dotnet SerialPort object
% https://learn.microsoft.com/fr-fr/dotnet/api/system.io.ports.serialport?view=dotnet-plat-ext-8.0
% Author: S. Delprat, UPHF, LAMIH UMR CNRS 8201
classdef FastSerialPort < handle
    properties (Access=public) 
        % dotNet System.IO.Ports.SerialPort object
        %   This is the underlying dotNet serial port object.
        %   Users should normaly interfere with this value
        SerialPort
    end
    properties(Access=private)
        EventListenerDataReceived=[]
        EventListenerErrorReceived=[]
        EventListenerPinChanged=[]
        
    end
        
    properties (GetObservable,GetAccess=public, SetAccess=private)
        % Gets the state of the Carrier Detect line for the port.
        % true if the carrier is detected; otherwise, false.
        CDHolding logical
        
        % Gets the state of the Clear-to-Send line.
        % true if the Clear-to-Send line is detected; otherwise, false.
        CtsHolding logical
        
        % Gets the state of the Data Set Ready (DSR) signal.
        % true if a Data Set Ready signal has been sent to the port; otherwise, false.
        DsrHolding logical
        
        % Gets a value indicating the open or closed status of the SerialPort object.
        % true if the serial port is open; otherwise, false. The default is false.
        IsOpen logical
        
        % Gets the number of bytes of data in the receive buffer.
        BytesToRead int32
        
        % Gets the number of bytes of data in the send buffer.
        BytesToWrite int32

    end
    properties (SetObservable)
        % Gets or sets the serial baud rate. Default value is 115200.
        BaudRate uint32  {mustBePositive(BaudRate)} = 115200;
        
        % Gets or sets the break signal state. Default value is false.
        BreakState logical = false
        
        % Gets or sets the standard length of data bits per byte.
        % Default is 8.
        % Must be greater or equal to 5 and lower or equal to 8
        DataBits  uint32  {mustBeGreaterThanOrEqual(DataBits,5),mustBeLessThanOrEqual(DataBits,8)}=8;

        % Gets or sets a value indicating whether null bytes are ignored when transmitted between the port and the receive buffer.
        DiscardNull  logical = false;
        
        % Gets or sets a value that enables the Data Terminal Ready (DTR) signal during serial communication. Default value is false.
        DtrEnable logical = false;
        
        % Gets or sets the byte encoding for pre- and post-transmission conversion of text.
        % Possible values are "ASCII","UTF8","UTF32","Unicode". 
        % Default value is "ASCII"
        Encoding string   {mustBeMember(Encoding,["ASCII"," UTF8","UTF32","Unicode"])} = "ASCII";

        % Gets or sets the handshaking protocol for serial port transmission of data using a value from Handshake.
        % Possible values are "RequestToSend", "RequestToSendXOnXOff","XOnXOff","None".
        % Defaut value is "None"
        Handshake {mustBeMember(Handshake,["RequestToSend"," RequestToSendXOnXOff","XOnXOff","None"])} = "None";
        
        % Gets or sets the value used to interpret the end of a call to the ReadLine() and WriteLine(String) methods.
        % Default value '\n'
        NewLine string  = string(char(10));
        
        % Gets or sets the parity-checking protocol. 
        % Possible values are "Even","Mark","None","Odd","Space". 
        % Default value is "None"
        Parity  string  {mustBeMember(Parity ,["Even","Mark","None","Odd","Space"])} = "None";

        %  Gets or sets the byte that replaces invalid bytes in a data stream when a parity error occurs. 
        % Default value is 63
        ParityReplace uint8   = 63;
    
        % Gets or sets the port for communications, including but not limited to all available COM ports.
        % Default value "None"
        PortName string = "None";
        
        % Gets or sets the size of the SerialPort input buffer.
        % Must be greater than or equal to 1 and lower than or equal to 2147483647.
        % Default value is 4096.
        ReadBufferSize uint32 {mustBeGreaterThanOrEqual(ReadBufferSize,1),mustBeLessThanOrEqual(ReadBufferSize,2147483647)} = 4096;
        
        % Gets or sets the number of milliseconds before a time-out occurs when a read operation does not finish.
        % Should be a value greater than or equal to one.
        % -1 indicates no time out.
        ReadTimeout int32 {mustBeValidTimeOut(ReadTimeout)} = 500;
        
        % Gets or sets the number of bytes in the internal input buffer before a DataReceived event occurs.
        % Default value is 1.
        ReceivedBytesThreshold uint32 {mustBePositive(ReceivedBytesThreshold)} = 1;
        
        % Gets or sets a value indicating whether the Request to Send (RTS) signal is enabled during serial communication.
        % Default value is false
        RtsEnable logical = false
        
        % Gets or sets the standard number of stopbits per byte.
        % Possible values are "One","OnePointFive","Two"
        % Default value is "One".
        StopBits  string   {mustBeMember(StopBits,["One","OnePointFive","Two"])} = "One";
        
        % Gets or sets the size of the serial port output buffer.
        % Must be greater than or equal to 1 and lower than or equal to 2147483647.
        % Default value is 2048.
        WriteBufferSize  uint32 {mustBeGreaterThanOrEqual(WriteBufferSize,1)} = 2048;
        
        % Gets or sets the number of milliseconds before a time-out occurs when a write operation does not finish.
        % Should be a value greater than or equal to one.
        % -1 indicates no time out.
        WriteTimeout uint32 {mustBeValidTimeOut(WriteTimeout)}  = 500;
        
        % This callback is exectued each time data has been received through the port 
        % Must have 2 arguments : DataReceivedCallback(source,event)
        % source is the FastSerialPortObject 
        DataReceivedCallback = []
        
        % This callback is called each time an error occurs
        % Must have 2 arguments : DataReceivedCallback(source,event)
        % source is the FastSerialPortObject 
        ErrorReceivedCallback = []
        
        

        % This callback is executed each time a non-data signal occurs on the Serial Port 
        % Must have 2 arguments : DataReceivedCallback(source,event)
        % source is the FastSerialPortObject 
        PinChangedCallback = []
    end

     
    methods
        function obj=FastSerialPort(NameValueArgs)
            % Create a FastSerialPort object.
            %
            % s=FastSerialPort
            % s=FastSerialPort(Name,Value,...)
            % Name-Value arguments:
            % + BaudRate (uint32), default 115200
            % + DataBits (5,6,7,8), default 8
            % + DiscardNull (logical), default false
            % + DtrEnable (logical), default false: Setting this to true will force an Arduino to reboot when port is openned
            % + Encoding ("ASCII"," UTF8","UTF32","Unicode"), default "ASCII"
            % + Handshake ("RequestToSend"," RequestToSendXOnXOff","XOnXOff","None"), default "None"
            % + NewLine (string), default \n
            % + Parity ("Even","Mark","None","Odd","Space"), default "None"
            % + ParityReplace (uint8), default 63: replacement character in case of parity fault
            % + PortName (string), default "None": Name of the COM port, example "COM3"
            % + ReadBufferSize (uint32), default 4096: size of the Read Buffer, must be strictly positive and lower than or equalt to 2147483647
            % + ReadTimeout (int32), default 500. Unit Millisecond. Stricltly positive value or -1 for infinite timeout
            % + ReceivedBytesThreshold (uint32), default 1
            % + RtsEnable (logical), default false
            % + StopBits ("One","OnePointFive","Two"), default "One"
            % + WriteBufferSize (uint32), defaut 2048
            % + WriteTimeout (uint32), defautl 500. Unit Millisecond. Stricltly positive value or -1 for infinite timeout
            arguments
                NameValueArgs.BaudRate     uint32  {mustBePositive(NameValueArgs.BaudRate)}  = 115200;
                NameValueArgs.DataBits     uint32  {mustBeGreaterThanOrEqual(NameValueArgs.DataBits,5),mustBeLessThanOrEqual(NameValueArgs.DataBits,8)}=8;
                NameValueArgs.DiscardNull  logical = false;
                NameValueArgs.DtrEnable    logical = true;
                NameValueArgs.Encoding     string   {mustBeMember(NameValueArgs.Encoding,["ASCII"," UTF8","UTF32","Unicode"])} = "ASCII";
                NameValueArgs.Handshake    string   {mustBeMember(NameValueArgs.Handshake,["RequestToSend"," RequestToSendXOnXOff","XOnXOff","None"])} = "None";
                NameValueArgs.NewLine      string  = string(char(10));
                NameValueArgs.Parity        string  {mustBeMember(NameValueArgs.Parity ,["Even","Mark","None","Odd","Space"])} = "None";
                NameValueArgs.ParityReplace uint8   = 63;
                NameValueArgs.PortName      string = "None";
                NameValueArgs.ReadBufferSize uint32 {mustBeGreaterThanOrEqual(NameValueArgs.ReadBufferSize,1),mustBeLessThanOrEqual(NameValueArgs.ReadBufferSize,2147483647)} = 4096;
                NameValueArgs.ReadTimeout    int32  {mustBeValidTimeOut(NameValueArgs.ReadTimeout)}   = 500;
                NameValueArgs.ReceivedBytesThreshold uint32 {mustBePositive(NameValueArgs.ReceivedBytesThreshold)} = 1
                NameValueArgs.RtsEnable       logical = false;
                NameValueArgs.StopBits        string   {mustBeMember(NameValueArgs.StopBits,["One","OnePointFive","Two"])} = "One";
                NameValueArgs.WriteBufferSize uint32 {mustBeGreaterThanOrEqual(NameValueArgs.WriteBufferSize,1)} = 2048;
                NameValueArgs.WriteTimeout    int32 {mustBeValidTimeOut(NameValueArgs.WriteTimeout)} = 500;
            end
            NET.addAssembly('System');
            obj.SerialPort=System.IO.Ports.SerialPort;
            % Add listener such that modifying the property allows changing
            % value
            addlistener(obj, 'BaudRate', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'BaudRate',src,event));
            addlistener(obj, 'BreakState', 'PostSet', @(src,event) obj.updateBreakState(obj,src,event));
            addlistener(obj, 'DataBits', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'DataBits',src,event));
            addlistener(obj, 'DiscardNull', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'DiscardNull',src,event));
            addlistener(obj, 'DtrEnable', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'DtrEnable',src,event));
            addlistener(obj, 'Encoding', 'PostSet', @(src,event) obj.updateEncoding(obj,src,event));
            addlistener(obj, 'Handshake', 'PostSet', @(src,event) obj.updateHandshake(obj,src,event));
            addlistener(obj, 'NewLine', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'NewLine',src,event));
            addlistener(obj, 'Parity', 'PostSet', @(src,event) obj.updateParity(obj,src,event));
            addlistener(obj, 'ParityReplace', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'ParityReplace',src,event));
            addlistener(obj, 'PortName', 'PostSet', @(src,event) obj.updatePortName(obj,src,event));
            addlistener(obj, 'ReadBufferSize', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'ReadBufferSize',src,event));
            addlistener(obj, 'ReadTimeout', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'ReadTimeout',src,event));
            addlistener(obj, 'ReceivedBytesThreshold', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'ReceivedBytesThreshold',src,event));
            addlistener(obj, 'RtsEnable', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'RtsEnable',src,event));
            addlistener(obj, 'StopBits', 'PostSet', @(src,event) obj.updateStopBits(obj,src,event));
            addlistener(obj, 'WriteBufferSize', 'PostSet', @(src,event) obj.updateSetSerialPort(obj,'WriteBufferSize',src,event));
            addlistener(obj, 'DataReceivedCallback', 'PostSet', @(src,event) obj.updateDataReceivedCallback(obj,'WriteBufferSize',src,event));
            addlistener(obj, 'ErrorReceivedCallback', 'PostSet', @(src,event) obj.updateErrorReceivedCallback(obj,'WriteBufferSize',src,event));
            addlistener(obj, 'PinChangedCallback', 'PostSet', @(src,event) obj.updatePinChangedCallback(obj,'WriteBufferSize',src,event));
            
            % Add listener to update the values read on the SerialPort
            addlistener(obj, 'BytesToRead', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'BytesToRead',src,event));
            addlistener(obj, 'BytesToWrite', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'BytesToWrite',src,event));
            addlistener(obj, 'CDHolding', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'CDHolding',src,event));
            addlistener(obj, 'CtsHolding', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'CtsHolding',src,event));
            addlistener(obj, 'DsrHolding', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'DsrHolding',src,event));
            addlistener(obj, 'IsOpen', 'PreGet', @(src,event) obj.updateGetSerialPort(obj,'IsOpen',src,event));

            % Initialize object
            fields=fieldnames(NameValueArgs);
            for i=1:length(fields)
                obj.(fields{i})=NameValueArgs.(fields{i});
            end

        end
        function val=get.BreakState(obj)
            if ~obj.SerialPort.IsOpen
              error('You cannot read BreakState if the Serial port is closed')  
            end
          val=obj.SerialPort.BreakState;  
        end
        function Close(obj)
            % Closes the port connection, sets the IsOpen property to false, and disposes of the internal Stream object
            %
            % s.Close()
            obj.SerialPort.Close();
        end
        function DiscardInBuffer(obj)
            % Discards data from the serial driver's receive buffer.
            %
            % s.DiscardInBuffer()
            obj.SerialPort.DiscardInBuffer();
        end
        function DiscardOutBuffer(obj) 
            % Discards data from the serial driver's transmit buffer.
            %
            % s.DiscardOutBuffer()
            obj.SerialPort.DiscardOutBuffer();
        end
        function Dispose(obj,disposing)
            % Releases the unmanaged resources used by the SerialPort and optionally releases the managed resources.
            %
            % s.Dispose(disposing)
            %   disposing (logical) : indicate if the managed resources needs to be released
            obj.SerialPort.Dispose(disposing);
        end
        function PortNames=GetPortNames(obj)
            % Gets an array of serial port names for the current computer.
            % 
            % PortNames=s.GetPortNames()
            %   PortNames: an array of string
            
            % Unique is needed as the API may send several times the COM
            % port when connection/deconection of the same device occurs
            PortNames=unique(string(obj.SerialPort.GetPortNames()));
        end
        function Open(obj)
            % Opens a new serial port connection.
            %
            % s.Open()
            % 
            % Requires that at least s.PortName has been set.
            if strcmp(obj.PortName,'None')
                error('You need to specify a port before opening the serial communication.');
            end
            obj.SerialPort.Open();
        end
        function buffer=CreateCharBuffer(obj,count)
            % Create a buffer that can be reused for different read
            %
            % buffer=s.CreateCharBuffer(count)
            %  count (uint32) : buffer size
            %  buffer (dotNet Char[]) : buffer object  
            arguments
                obj
                count uint32 {mustBePositive(count)}
            end
            buffer=NET.createArray('System.Char',count);
        end
        function [data,nbRead]=ReadCharArray(obj,count,buffer)
            % Reads count bytes from the SerialPort input buffer and output them as char
            %
            % [data,nbRead]=s.ReadCharArray(count)
            % [data,nbRead]=s.ReadCharArray(count,buffer)
            %
            %   count (uint32)                   : number of byte to read
            %   buffer (dotNet Char[]), optional : buffer object created with s.CreateCharBuffer
            %   data (char)                      : array of char
            %   nbRead (uint32)                  : number of byte read from the serial port
            % 
            % When using buffer, only the first nbRead bytes are relevant.
            % If the buffer is larger than count or if only fewer bytes than
            % count are available, then the trailing data in buffer are not
            % modified
            if nargin==2
                buffer=NET.createArray('System.Char',count);
            end
            nbRead=obj.SerialPort.Read(buffer,0,count);
            data=char(System.String(buffer)); % Not really satisfying, may be improved
        end
     
        
        function str=ReadExisting(obj)
            % Reads all immediately available bytes, based on the encoding, in both the stream and the input buffer of the fastSerialPort object.
            % 
            % str=s.ReadExisting()
            %   str (string) : string containing all received char
            %
            % Returns a string with the contents of the stream and the input buffer of the SerialPort object.
            str=string(obj.SerialPort.ReadExisting());
        end
        function str=ReadLine(obj)
            % Reads up to the NewLine value in the input buffer.
            % 
            % str=ReadLine()
            %  str (string) : line read
            str=string(obj.SerialPort.ReadLine());
        end
        function buffer=CreateByteBuffer(obj,count)
            % Create a buffer that can be reused for different read operations with s.ReadByteArray
            % 
            % buffer=s.CreateByteBuffer(count)
            %   count (uint32)         : buffer size
            %   buffer (dotNet Byte[]) : buffer
            arguments
                obj
                count uint32 {mustBePositive(count)}
            end
            buffer=NET.createArray('System.Byte',count);
        end
        function [data,nbRead]=ReadByteArray(obj,count,buffer)
            % Reads count bytes from the SerialPort input buffer and output them as char
            %
            % [data,nbRead]=s.ReadByteArray(count)
            % [data,nbRead]=s.ReadByteArray(count,buffer)
            %
            %   count (uint32)                   : number of byte to read
            %   buffer (dotNet Byte[]), optional : buffer object created with s.CreateByteBuffer
            %   data (uint8)                     : array of uint8
            %   nbRead (uint32)                  : number of byte read from the serial port
            %
            % When using buffer, only the first nbRead bytes are relevant.
            % If the buffer is larger than count or if only fewer bytes than
            % count are available, then the trailing data in buffer are not
            % modified
            if nargin==2
                buffer=NET.createArray('System.Byte',count);
            end
            nbRead=obj.SerialPort.Read(buffer,0,count);
            data=buffer.uint8;
        end
        function val=ReadByte(obj)
            % Synchronously reads one byte from the SerialPort input buffer.
            %
            % val=s.ReadByte()
            %    val (uint8)     : value read
            %
            % Throw an error is no byte is available (use s.BytesToRead to check available data) 
            data=obj.SerialPort.ReadByte();
            val=uint8(data);
            
        end
        function val=ReadChar(obj)
            % Synchronously reads one character from the SerialPort input buffer.
            %
            % s.val=s.ReadChar()
            %    val (char)     : value read
            % 
            % This method reads one complete character based on the encoding.
            % Throw an error is no byte is available (use s.BytesToRead to check available data) 
            val=char(obj.SerialPort.ReadChar());
        end
        function str=ReadTo(obj,val)
            % Reads a string up to the specified value in the input buffer.
            %
            % str=s.ReadTo(val)
            %   val (string): A value that indicates where the read operation stops. 
            %
            % Returns the contents of the input buffer up to the specified value.
            str=string(obj.SerialPort.ReadTo(val));
        end
        function WriteString(obj,str)
            % Writes the specified string to the serial port.
            %
            % s.WriteString(str)
            %    str (string) : The string for output
            obj.SerialPort.Write(str);
        end
        function WriteByte(obj,data)
            % Writes a single byte to the serial port
            %
            % s.WriteByte(data)
            %   data (uint8) : value to write
            obj.SerialPort.Write(data,0,1);
        end
        function WriteChar(obj,data)
            % Writes a single char to the serial port
            %
            % s.WriteChar(data)
            %   data (char) : value to write
            obj.SerialPort.Write(char(data),0,1);
        end
        
        function WriteArray(obj,data,offset,count)
            % Writes a specified number of bytes (char or uint8) to the serial port using data from a buffer.
            %
            % s.WriteArray(data,offset,count)
            %   data : The byte/char array that contains the data to write to the port.
            %   Offset (int32) : The zero-based byte offset in the buffer parameter at which to begin copying bytes to the port.
            %   Count (int32): The number of bytes to write.
            if isstring(data)
                % Only char array are supported
                data=char(data);
            end
            obj.SerialPort.Write(data,offset,count);
        end
        function WriteLine(obj,str)
            % Writes the specified string and the NewLine value to the output buffer.
            % 
            % s.WriteLine(str)
            %  str (string) : string to be writen
            obj.SerialPort.WriteLine(str);
        end
        function WaitForDataIn(obj, count, timeout)
            % Wait until the specified amount of data is received in the reception buffer. 
            % s.WaitForDataIn (count, timeout)
            %   count   (uint32) : number of expected bytes
            %   timeout (uint32), optional : maximum waiting time in milliseconds
            % 
            % If a timeout value is passed, then the function exits once
            % the specified time is reached
            if nargin==2
                % No timeout
                while (obj.SerialPort.BytesToRead<count)
                end
            else
                % Use timeout
                start=tic;
                while (obj.SerialPort.BytesToRead<count) && (toc(start)<timeout/1000)
                end
            end
        end
        function WaitForDataOut(obj, count, timeout)
            % Wait until the number of byte in the emission buffer is less or equal to count, or that the allowed time is ellapsed
            % s.WaitForDataOut (count, timeout)
            %   count   (uint32) : number of max bytes in the emission buffer
            %   timeout (uint32), optional : maximum waiting time in milliseconds
            % 
            % If a timeout value is passed, then the function exits once
            % the specified time is reached
            if nargin==2
                % Do not use timeout
                while (obj.SerialPort.BytesToRead>count)
                end
            else
                % Use timeout
                start=tic;
                while (obj.SerialPort.BytesToRead>count) && (toc(start)<timeout/1000)
                end
            end
        end
        
        function delete(obj)
           % delete the object. Close the port if it is opened
            if obj.SerialPort.IsOpen()
                obj.SerialPort.Close();
            end
        end
    end
   
    methods (Static, Access=private)
        function updateSetSerialPort(obj,field,varargin)
            obj.SerialPort.(field)=obj.(field);
        end
        function updateBreakState(obj,varargin)
          if ~obj.SerialPort.IsOpen && obj.BreakState
            obj.BreakState=false;
            error('You cannot set BreakState to true if the Seria port is closed');
          end
          obj.SerialPort.BreakState=obj.BreakState;
        end
        function updateEncoding(obj,varargin)
            switch obj.Encoding
                case "ASCII"
                    obj.SerialPort.Encoding=System.Text.Encoding.ASCII;
                case "UTF8"
                    obj.SerialPort.Encoding=System.Text.Encoding.UTF8;
                case "UTF32"
                    obj.SerialPort.Encoding=System.Text.Encoding.UTF32;
                case "Unicode"
                    obj.SerialPort.Encoding=System.Text.Encoding.Unicode;
                otherwise
                    error("Unknown Encoding value");
            end
        end
        function updateHandshake(obj,varargin)
            switch obj.Handshake
                case "RequestToSend"
                    obj.SerialPort.Handshake=System.IO.Ports.Handshake.RequestToSend;
                case "RequestToSendXOnXOff"
                    obj.SerialPort.Handshake=System.IO.Ports.Handshake.RequestToSendXOnXOff;
                case "XOnXOff"
                    obj.SerialPort.Handshake=System.IO.Ports.Handshake.XOnXOff;
                case "None"
                    obj.SerialPort.Handshake=System.IO.Ports.Handshake.None;
                otherwise
                    error("Unknown Handshake value");
            end
        end    
         function updateParity(obj,varargin)
                switch obj.Parity
                case "Even"
                    obj.SerialPort.Parity=System.IO.Ports.Parity.Even;
                case "Mark"
                    obj.SerialPort.Parity=System.IO.Ports.Parity.Mark;
                case "None"
                    obj.SerialPort.Parity=System.IO.Ports.Parity.None;
                case "Odd"
                    obj.SerialPort.Parity=System.IO.Ports.Parity.Odd;
                case "Space"
                    obj.SerialPort.Parity=System.IO.Ports.Parity.Space;
              
                otherwise
                    error("Unknown Parity value");
            end
         end    
         function updatePortName(obj,varargin)
            % Check that the port exist
            if strcmp(obj.PortName,"None")
                obj.SerialPort.Close();
                return
            end
            obj.SerialPort.PortName=obj.PortName;
            
         end
         function updateStopBits(obj,varargin)
             obj.SerialPort.StopBits=System.IO.Ports.StopBits.(obj.StopBits);
         end
         function updateGetSerialPort(obj,field,varargin)
             % Read field on the serial object and duplicate it on the
             % properties
             obj.(field)=obj.SerialPort.(field);
         end
         function updateDataReceivedCallback(obj,varargin)
            % Set the DataReceivedCallback event
            if isempty(obj.DataReceivedCallback) 
                % Empty callback, the user may want to delete any event
                % listener
                if ~isempty(obj.EventListenerDataReceived)
                    % Remove event listener
                    obj.EventListenerDataReceived.Enabled=false;
                    delete(obj.EventListenerDataReceived);
                    obj.EventListenerDataReceived=[];
                end
                return
            end
                
            if ~isa(obj.DataReceivedCallback,'function_handle') 
                obj.DataReceivedCallback=[];
                error('FastSerialPort:DataReceivedCallback must be a function handle');
            end
            if nargin(obj.DataReceivedCallback)~=2
                obj.DataReceivedCallback=[];
                error('FastSerialPort:DataReceivedCallback needs at two arguments (src,event)');
            end
            % Every thing is fine
            obj.EventListenerDataReceived=addlistener(obj.SerialPort,'DataReceived',@(src,event) obj.DataReceivedCallback(obj,event));
         end      
         function updateErrorReceivedCallback(obj,varargin)
            % Set the ErrorReceivedCallback event
            if isempty(obj.ErrorReceivedCallback) 
                %  Empty callback, the user may want to delete any event
                % listener
                if ~isempty(obj.EventListenerErrorReceived)
                    % Remove event listener
                    delete(obj.EventListenerErrorReceived);
                    obj.EventListenerErrorReceived=[];
                end
                return
            end
                
            if ~isa(obj.ErrorReceivedCallback,'function_handle') 
                obj.ErrorReceivedCallback=[];
                error('FastSerialPort:ErrorReceivedCallback must be a function handle');
            end
            if nargin(obj.ErrorReceivedCallback)~=2
                obj.ErrorReceivedCallback=[];
                error('FastSerialPort:ErrorReceivedCallback needs at two arguments (src,event)');
            end
            % Every thing is fine
            obj.ErrorReceivedCallback=addlistener(obj.SerialPort,'ErrorReceived',@(src,event) obj.ErrorReceivedCallback(obj,event));
         end
         
         function updatePinChangedCallback(obj,varargin)
            % Set the PinChanged event
            if isempty(obj.PinChangedCallback) 
                %  Empty callback, the user may want to delete any event
                % listener
                if ~isempty(obj.EventListenerPinChanged)
                    % Remove event listener
                    delete(obj.EventListenerPinChanged);
                    obj.EventListenerPinChanged=[];
                end
                return
            end
                
            if ~isa(obj.PinChangedCallback,'function_handle') 
                obj.PinChangedCallback=[];
                error('FastSerialPort:PinChangedCallback must be a function handle');
            end
            if nargin(obj.PinChangedCallback)~=2
                obj.PinChangedCallback=[];
                error('FastSerialPort:PinChangedCallback needs at two arguments (src,event)');
            end
            % Every thing is fine
            obj.EventListenerPinChanged=addlistener(obj.SerialPort,'PinChanged',@(src,event) obj.PinChangedCallback(obj,event));
         end
         
         

    end
end

function mustBeValidTimeOut(val)
if val<=0 &&  val~=-1
    error('The timeout must be -1 for infinite timeout or strictly positive')
end
end