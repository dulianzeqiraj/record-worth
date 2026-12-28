function [w,s] = wo_worth(o)
% Worth of a record from the rows of wo_compare: the share of the mean square
% error that disappears. w claimed, real, corrected, left out (all draws
% together); s the spread between the draws.
i = [1 3 5 7];
w = 1 - mean(o(:,i),1)./mean(o(:,i+1),1);
s = std(1 - o(:,i)./o(:,i+1),0,1);
end
