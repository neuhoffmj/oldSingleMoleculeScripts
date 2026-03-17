% File: http://web.mit.edu/8.13/matlab/Examples/maxboltz.m
% Date: 2008-June-13
% Author: Scott Sewell


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Plots a maxwell-boltzmann distribution of neutron velocities
% See Kittel and Kroemer 'Thermal Physics' for details
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
m= 3.3E-21;            % amu dna origami= 2x10^9, but in kg
%M= 20000;           % kg/mol air = 0.029
T_neutrons= 273; 	% kelvin
k= 1.38066E-23; 	% Boltzmann constant in J/K
R= .000000012;          % arm length in nm
vprob_273=sqrt(k*T_neutrons/m)	% m/s
v=[0:.01:5*vprob_273];	% create a molecular speed variable of decent range
Nv_273=4*3.14*(m/(2*3.14*k*T_neutrons))^.5*R*exp(-m*v.^2/(2*k*T_neutrons));
Nv_323=4*3.14*(m/(2*3.14*k*323))^.5*R*exp(-m*v.^2/(2*k*323));	

figure; 
plot(v,Nv_273,'.');
title('Maxwell-Boltzmann Distribution of Origami Arms');
xlabel('Velocity [rad s^{-1}]');
ylabel('N(v)dv');
hold on;
plot(v,Nv_323,'*');
legend('T=273K','T=323K');