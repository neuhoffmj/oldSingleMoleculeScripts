function [ matches, LengthListA, LengthListB ] = colocalizeMasks (mask1, mask2)

%This function compares two matricies to see how many pairs of
%coincidental elements exist within 3x3 squares. If you recieve
%an output larger than the mask with more entries, it means the field is
%too crowded. The inputs to this function are two text files produced by
%the "Find Maxima" function of ImageJ.

MaskListA = dlmread(mask1,'',1,1)
MaskListB = dlmread(mask2,'',1,1)
LengthListA = length(MaskListA)
LengthListB = length(MaskListB)
matches = 0;

h = scatter(MaskListA(:,1),MaskListA(:,2),9,'b', 'x');
hold on
h = scatter(MaskListB(:,1),MaskListB(:,2),9,'r');
hold off
pbaspect([1 2 1])

if LengthListA > LengthListB
    LongerList = MaskListA;
    ShorterList = MaskListB;
else
    LongerList = MaskListB;
    ShorterList = MaskListA;
end

ShorterList = sortrows(ShorterList,1);

for i=1:length(LongerList)
    for j=1:length(ShorterList)
        if abs(LongerList(i,1)-ShorterList(j,1)) < 3
            if abs(LongerList(i,2)-ShorterList(j,2)) < 3
                matches = matches + 1;
            else
                continue
            end
        end
        if ShorterList(j,1) - LongerList(i,1) > 3
                break
        end
    end
end
npts=256*128;
expectedM = LengthListA*LengthListB*9/npts
end
    
    