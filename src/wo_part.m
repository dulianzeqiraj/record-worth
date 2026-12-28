function [o,w] = wo_part(r,g,wells,user)
% Records and goals of some wells, each of which belongs to one user.
%   r, g   records and goals of all wells; every user has one goal at every well
%   wells  numbers of the places;   user  number of the user of each of them
[~,j] = ismember(wells,r.place);
o.G = r.G(:,j);  o.r = r.r(j);  o.block = 1:numel(j);  o.cost = r.cost(j);  o.place = wells;
w.name = g.name;  w.weight = g.weight;  w.user = user;  w.place = wells;
w.Z = zeros(size(o.G));
for i = 1:numel(wells)
    w.Z(:,i) = g.Z(:,g.place == wells(i) & g.user == user(i));
end
w.scale = wo_scale(w.Z,user);
end
