function u = wo_screen(G,z)
% Values whose correlation with the goal among the N members is stronger than
% 2/sqrt(N); the others are not used in the update.
A = G - mean(G,1);  y = z - mean(z);
q = (y'*A)./sqrt(sum(A.^2,1)*sum(y.^2));
u = abs(q) > 2/sqrt(numel(z));
end
