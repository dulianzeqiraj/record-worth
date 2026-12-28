function [weight,rule] = wo_rules(shared)
% Plans that are compared: one for each user alone, then two shared plans.
U = numel(shared);
weight = [eye(U); shared; shared];
rule = [repmat({'sum'},1,U+1), {'worst'}];
end
