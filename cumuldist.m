
function cumuldist = cumuldist(filename)
    events = load(filename);
    sorted = sort(events);
    cumdist = [];
    for index = 2:length(sorted)
        lastevent = sorted(index-1);
    
        if lastevent ~= sorted(index)       
         cumdist = cat(1,cumdist, [sorted(index-1), index-1]);
        end
    end
    if lastevent == sorted(index)       
            cumdist = cat(1,cumdist, [sorted(length(sorted)), length(sorted)]);
    end
    csvwrite(strcat(filename, 'cumdist'), cumdist);
end