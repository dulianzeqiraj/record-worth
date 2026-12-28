function [z,Y] = wo_middle_of(Z)
% Mean of every goal and the differences from it. A gap (NaN) counts neither in the
% mean nor in the differences, where it becomes zero.
gap = isnan(Z);  Y = Z;  Y(gap) = 0;
z = sum(Y,1)./sum(~gap,1);
Y = Y - z;  Y(gap) = 0;
end
