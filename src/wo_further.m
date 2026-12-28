function wo_further(w,pilot,results,task)
% Further analysis of the wells, made after the field test and not part of its plan.
%   1        the record of a year at the wells: independent values, and why the
%            explicit correction is too favourable
%   2 to 5   other ways to use the 52 weeks with 50, 100, 200 and 400 members
%   6        substitute wells: distance of the chosen well, and the example of Figure 1
%   7        map of the wells
%   8 to 10  the second field test with 100 further draws of 10, 15 and 20 years
wells = setdiff(1:size(w.level,2),pilot);
if task <= 5
    c = wo_cases(w,wells,2001:2022);
end
if task == 1
    s = wo_spread(c,[1 4 13 26 52],[0.02 0.05 0.10]);
    name = 'further_spread';
elseif task <= 5
    N = [50 100 200 400];  draws = [1000 1000 1000 500];  k = task - 1;
    s = wo_other_ways(c,N(k),draws(k),200,0.05,1000*k);
    name = sprintf('further_ways_%d',N(k));
elseif task == 6
    s = wo_example_wells(w,wells);
    name = 'further_example';
elseif task == 7
    s = wo_well_map(w,pilot,wells);
    name = 'wells_map';
else
    N = [10 15 20];  N = N(task - 7);
    s = wo_standin_spread(w,pilot,N,100,40000 + 100*task);
    name = sprintf('further_standin_%d',N);
end
wo_save(results,name,s);
end
