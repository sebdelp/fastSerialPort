clearvars
close all
clc

% This code pcode all the mfiles
exeAddPath;

originalFolder=pwd;
pcodeRecursive('code');
%deltePcodeRecursive('..\code')
cd(originalFolder);

% Remove slrpj.p
% cd('..\ToolboxCode\SimulinkBlock\')
% delete('slblocks.p')
% % open_system('Acrome.slx');
% % set_param(gcs,'EnableLBRepository','on');
% % close_system('Acrome.slx');

% Modify the simulink library
% cd(originalFolder);



function pcodeRecursive(folder)
fprintf('Pcoding in %s\n',folder);
cd(folder)
pcode('*.m');
list=dir('*.*');
for i=1:length(list)
    fullfilename=fullfile(list(i).folder,list(i).name);
    
    if (list(i).name(1)~='.') && isfolder(fullfilename)
       pcodeRecursive(fullfilename) ;
    
    end
end
end

function deltePcodeRecursive(folder)
fprintf('deleting pcode in %s\n',folder);
cd(folder)
delete('*.p');
list=dir('*.*');
for i=1:length(list)
    fullfilename=fullfile(list(i).folder,list(i).name);
    
    if (list(i).name(1)~='.') && isfolder(fullfilename)
       deltePcodeRecursive(fullfilename) ;
    
    end
end
end