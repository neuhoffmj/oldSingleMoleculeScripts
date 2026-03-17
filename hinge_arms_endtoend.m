function hinge_arms()

ssDNA_pb = .7;
dsDNA_pb = .34;
sDNA_pb = .58;
num_ssLinker = 4
kuhn_length_nm = 6

longer_arm = 132 * dsDNA_pb;
shorter_arm= 36 *dsDNA_pb;
shorter_arm= 21;

%%plot 19L
x = 1:1:30;
dsDNA_length = [];
ssDNA_length = [];
for i = 1:30
    
    if i <= 19
        dsDNA_length(i) = (ssDNA_pb * num_ssLinker) + ((19 - i) * ssDNA_pb) + (i * dsDNA_pb)
        ssDNA_length(i) = 2*kuhn_length_nm* sqrt(ssDNA_pb * (num_ssLinker + i) / kuhn_length_nm);
    else
        dsDNA_length(i) = ssDNA_pb * num_ssLinker + i * dsDNA_pb;
        ssDNA_length(i) = 2*kuhn_length_nm* sqrt(ssDNA_pb * (num_ssLinker + i) / kuhn_length_nm);
        
    end
end

figure()
plot (x, 2*180*asin(dsDNA_length/2/shorter_arm)/pi)
hold on
plot (x, 2*180*asin(dsDNA_length/2/longer_arm)/pi)
hold on
%plot (x, 180*asin(ssDNA_length/2/shorter_arm)/pi)
hold on

%% plot 13L
x = 1:1:30;
dsDNA_length = [];
ssDNA_length = [];
for i = 1:30
    
    if i <= 13
        dsDNA_length(i) = ssDNA_pb * num_ssLinker + (13 - i) * ssDNA_pb + i * dsDNA_pb;
        ssDNA_length(i) = kuhn_length_nm* sqrt(ssDNA_pb * (num_ssLinker + i) / kuhn_length_nm);
    else
        dsDNA_length(i) = ssDNA_pb * num_ssLinker + i * dsDNA_pb;
        ssDNA_length(i) = kuhn_length_nm* sqrt(ssDNA_pb * (num_ssLinker + i) / kuhn_length_nm);
        
    end
end


%plot (x, 180*asin(dsDNA_length/2/shorter_arm)/pi)
hold on
%plot (x, 180*asin(ssDNA_length/2/shorter_arm)/pi)
hold on

%% plot other things
plot ([5,7,8,9,10,11,13,19], [36.7,36.3,32.4,29.7,30.8,32.1,33.4,32.9])
plot ([4,5,6,7,8,9,10,11,14], [31,42,44,36,37,35,37,36,37])
xlabel ("Number of Complementary Bases (bp)")
ylabel ("Hinge Angle (degrees)")
axis ([0, 30, 0, 60]);
%legend("19L Closed Angle", "19L exHinge Closed Angle", ,"13L Closed Angle", "13L Kuhn Angle", "3.3.0 Observed", "3.3.3 Observed")
legend("19L Closed Angle", "19L exHinge", "3.3.0 Observed", "3.3.3 Observed")