function [A,i] = wo_autumns(w,wells)
% Autumn levels of the years 1991 to 2022 (years by wells) for the wells i with
% enough observed weeks in every autumn. Every column has the mean 0 and the
% standard deviation 1.
years = 1991:2022;
A = zeros(numel(years),numel(wells));  ok = true(1,numel(wells));
for k = 1:numel(years)
    [A(k,:),g] = wo_autumn(w,wells,years(k));
    ok = ok & g;
end
i = wells(ok);
A = A(:,ok);
A = (A - mean(A,1))./std(A,0,1);
end
