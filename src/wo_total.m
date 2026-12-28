function t = wo_total(E,weight,rule)
% One number for the errors E of the users (cases by users): their weighted sum or
% the largest error among the users with a weight above zero.
if strcmp(rule,'sum')
    t = E*weight(:);
elseif strcmp(rule,'worst')
    t = max(E(:,weight > 0),[],2);
else
    error('The rule %s is not known. It must be sum or worst.',rule);
end
end
