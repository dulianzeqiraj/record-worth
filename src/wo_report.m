function s = wo_report(G,z,r)
% Worth of a planned record, from the runs of any model.
%   G  record of every run without noise (runs by values)
%   z  quantity that has to be forecast, one value for every run
%   r  noise variance of every value of the record, or one number for all of them
% Results:
%   apparent                      worth from the same runs that give the gain
%   cross_validated               worth from leave-one-out cross-validation
%   noise_factor                  factor on r with the smallest leave-one-out error
%   cross_validated_with_factor   cross-validated worth with a noise factor, which is
%                                 chosen again for every run left out
%   independent_values            number d of independent values in the record
%   runs_wanted                   10 d runs; they kept the error within about 10 per cent of its
%                                 minimum in the simulated aquifer, the wells needed about 15 d
z = z(:);  N = numel(z);
if numel(r) == 1, r = r*ones(1,size(G,2)); end
f = wo_fit(G,z,r);
none = N/(N - 1)*f.prior;                  % leave-one-out error without the record
s.apparent = 1 - f.claimed/f.prior;
s.cross_validated = 1 - mean(wo_leftout(G,z,r))/none;
s.noise_factor = wo_factor(G,z,r,wo_factors());
s.cross_validated_with_factor = 1 - mean(wo_repeated(G,z,r))/none;
s.independent_values = f.d;
s.runs_wanted = ceil(10*f.d);
end
