function day = wo_day(words,form)
% Day numbers from texts such as 2022-03-15. The format shows the places of the
% year (yyyy), the month (mm) and the day (dd). Anything after them is ignored.
% Without a day in the format, the middle of the month is used.
if isempty(words), day = zeros(0,1);  return, end
s = char(words) - '0';
i = strfind(form,'yyyy');  j = strfind(form,'mm');  k = strfind(form,'dd');
at = [i:i+3 j:j+1 k:k+1];
if size(s,2) < max(at) || any(any(s(:,at) < 0 | s(:,at) > 9))
    error('Some dates do not have the format %s, for example %s.',form,words{1});
end
if isempty(k), number = 15; else, number = s(:,k:k+1)*[10; 1]; end
day = datenum(s(:,i:i+3)*[1000; 100; 10; 1],s(:,j:j+1)*[10; 1],number);
end
