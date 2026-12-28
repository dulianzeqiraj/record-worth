function [record,left] = wo_best_plan(m,block,noise,weight,rule,most)
% Plan chosen from the moments of all runs, one record after the other. left: true
% error of every goal after every record (records by goals). Every goal is a user.
M = max(block);  record = zeros(1,most);  left = zeros(most,numel(m.s2));
for k = 1:most
    v = inf(M,numel(m.s2));
    for j = setdiff(1:M,record(1:k-1))
        item = find(ismember(block,[record(1:k-1) j]));
        v(j,:) = wo_true(m,item,noise(item));
    end
    [~,record(k)] = min(wo_total(v,weight,rule));
    left(k,:) = v(record(k),:);
end
end
