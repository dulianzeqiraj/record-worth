function wo_stroke(a,x,y,thick,colour)
% Curve drawn as an area with the thickness thick in points, so that a thick line through many
% points keeps a smooth edge. The limits, the scales and the position of the axes a
% must have been set before.
p = get(a,'Position');  u = get(a,'Units');
if ~strcmp(u,'centimeters'), error('wo_stroke needs axes in centimetres.'); end
[X,bx] = to_cm(x(:),get(a,'XLim'),p(3),get(a,'XScale'));
[Y,by] = to_cm(y(:),get(a,'YLim'),p(4),get(a,'YScale'));
k = isfinite(X) & isfinite(Y);  X = X(k);  Y = Y(k);
k = [true; hypot(diff(X),diff(Y)) > 1e-5];  X = X(k);  Y = Y(k);
n = numel(X);  r = thick*2.54/72/2;
d = [diff(X) diff(Y)];  d = r*d./(hypot(d(:,1),d(:,2))*[1 1]);
V = [X(1:n-1)-d(:,2) Y(1:n-1)+d(:,1); X(2:n)-d(:,2) Y(2:n)+d(:,1); ...
     X(2:n)+d(:,2) Y(2:n)-d(:,1); X(1:n-1)+d(:,2) Y(1:n-1)-d(:,1)];
F = reshape(1:4*(n-1),n-1,4);                       % one rectangle for every piece
m = 12;  t = 2*pi*(0:m-1)/m;                        % and one disc for every point
D = [reshape(X*ones(1,m) + r*ones(n,1)*cos(t),[],1) reshape(Y*ones(1,m) + r*ones(n,1)*sin(t),[],1)];
E = reshape(1:n*m,n,m);
patch('Parent',a,'Vertices',[bx(V(:,1)) by(V(:,2))],'Faces',F,'FaceColor',colour,'EdgeColor','none');
patch('Parent',a,'Vertices',[bx(D(:,1)) by(D(:,2))],'Faces',E,'FaceColor',colour,'EdgeColor','none');
end

function [c,back] = to_cm(v,limit,long,scale)
% From the units of an axis to centimetres, and the way back.
if strcmp(scale,'log')
    q = long/log(limit(2)/limit(1));
    c = log(v/limit(1))*q;  back = @(c) limit(1)*exp(c/q);
else
    q = long/(limit(2) - limit(1));
    c = (v - limit(1))*q;  back = @(c) limit(1) + c/q;
end
end
