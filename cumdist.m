
function cumdist = cumdist(filename)
    events = load(filename);
    sorted = sort(events);
    cumdist = {};
    for index = 2:length(sorted)
        lastevent = sorted(index-1);

        if lastevent ~= sorted(index)       
            cumdist = {cumdist, {sorted(index-1), index-1}};
        end
    end
    if lastevent == sorted(index)       
            cumdist = {cumdist, {sorted(length(sorted)), length(sorted)}};
    end
    csvwrite((filename+'cumdist.csv'), cumdist);
end