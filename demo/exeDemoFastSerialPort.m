clearvars
close all
clc

% =======================================================================
% This demo demonstrate how to use the FastSerialPort object
% It requires and arduino programmed with the simpleFeedback.ino sketch
% =======================================================================

% Parameters:
ComPort='COM5'; %  Change this to the arduino COM port value

edit(which('simpleFeedback.ino'))
addpath('..\code')
