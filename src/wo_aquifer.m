function wo_aquifer(p,work,results,task,draws)
% Tests with the simulated aquifers. Every task writes one file:
%   1 to 4   one instrument with 50, 100, 200 and 400 members: logger 1.2 km
%            from the sea, eight loggers, tide gauge, rain gauge
%   5        all runs together: goal, worth of every logger and of every cell
%   6 to 8   one to six loggers, chosen one after the other by 50, 100 and 200 members
% The number of draws can be given for a quick trial.
if task <= 4
    names = {'logger','eight','tide','rain'};
    if nargin < 5, draws = 400; end
    s = wo_instrument(p,work,task,draws);
    name = ['aquifer_' names{task}];
elseif task == 5
    s = wo_reference(p,work);
    name = 'aquifer_reference';
else
    N = [50 100 200];  N = N(task-5);
    if nargin < 5, draws = 200; end
    s = wo_network(p,work,N,draws);
    name = sprintf('aquifer_network_%d',N);
end
wo_save(results,name,s);
end
