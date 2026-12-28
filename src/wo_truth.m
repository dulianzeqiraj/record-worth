function e = wo_truth(f,C,c,s2,gm,zm)
% Real mean square error of the update f from the covariances of all runs:
%   C  of the record,  c  between record and goal,  s2  of the goal,  gm, zm  means
k = f.gain./f.scale';
e = s2 - 2*k'*c + k'*C*k + (f.zm - zm - (f.gm - gm)*k)^2 + f.noise;
end
