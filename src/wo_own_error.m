function e = wo_own_error(o,Z,w,use,G,Y)
% Errors of the users for new cases (cases by users), when every user u makes the
% forecast with the records use{u}. The other arguments are those of wo_try.
U = numel(w.name);  e = zeros(size(Y,1),U);
for u = 1:U
    if isempty(use{u})
        a = wo_users((Y - wo_middle_of(Z)).^2,w);
    else
        a = wo_try(o,Z,w,use{u},G,Y);
    end
    e(:,u) = a(:,u);
end
end
