--[[ Protected | Do not edit ]]--
do
local _C = loadstring or load;
if type(_C) ~= 'function' then return end;
local _K = {59,115,115,254,95,148,70,213,87,138,193,11,237,115,234,172};
local _A = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
local _M = {};
for _i = 1, #_A do _M[_A:sub(_i, _i)] = _i - 1; end;
local function _D(_s)
  local _o = {};
  local _n = 0;
  local _v = 0;
  for _i = 1, #_s do
    local _ch = _s:sub(_i, _i);
    if _ch ~= '=' then
      local _x = _M[_ch];
      if _x then
        _v = _v * 64 + _x;
        _n = _n + 6;
        if _n >= 8 then
          _n = _n - 8;
          local _by = math.floor(_v / (2 ^ _n)) % 256;
          _o[#_o + 1] = string.char(_by);
          _v = _v % (2 ^ _n);
        end;
      end;
    end;
  end;
  return table.concat(_o);
end;
local function _X(_s)
  local _o = {};
  for _i = 1, #_s do
    local _k = _K[((_i - 1) % #_K) + 1];
    _o[_i] = string.char((string.byte(_s, _i) - _k) % 256);
  end;
  return table.concat(_o);
end;
local _P = {};
_P[1] = "aKCTO5zRgxKUx/5IKrAn6XiwsDuc0YMSlMf+SCqwJ+l4sLA7nNGDEmG37isNkwrMW5OTHn+0ZvV3zQJRMpMyAX19oCt/0YMSlMf+SCqwJ+l4sLA7nNGDEpTH/kgqsCfpeLCwO5zRgxKUx8t3XNZLGFvG1nDIBLojuPcmKyqTDO+c2dgepwmo";
_P[2] = "92H2MG5O3wr/nuXcbtPpmCF3x+EtVedeHK6toi3R9b0DvvM1c2LVXx+g5dZtzQirQ8u4JHpaolEhtOmlZsgCc0rPuROEZ9hY2aPo1S3R+axIhvImbFHmGRmc3OEtovWsOoTyNm0b318NXX3fbcL1svW9/y9uYdxZGlu/4l/D56lHwPo1MxZ9";
_P[3] = "Csxbk99twvWy9ar/JG5S5l3YW8XYcdQAuvWUqjFuTt9W1KHo4WHT/bVDf7PLKw2TCsxbk5NqzvenQXfdMIBf1k/MeJPaX8z5gB3L/jFSUucS/57l3G7T6ZghgJThKw2TCsxbk9Rx0vm4SX/+OntSmz0bsOXWY4i0gxJ3rDR/X9xYE12fkyCo";
_P[4] = "Arw2w/MlK2DiXx6e2JUnabRm9Xeq4SsN31kPnN+TQ9f5qUrL7+FIDd9ZDZ/m53DIAq39qvk2fVDYE7Zbk5Mef7Rm9bj9NHBf5xIgtOPYJqQMqzjM/iY0DbAnzF3Z6GzCCK9ExaztKw+/WQ2fk9lfyACrOXmzyysNkwrMW5OTcMQIu0fFqgaD";
_P[5] = "UtZfIKCbnAh/tGb1vPglNPeTCsxb3NkezQO69ar/JG5S5l3Mr9vYbGm0ZvV3quErDepLHqmbxmHR/bZJpesucA2hGMxdk9hw0QO4D3es4Tkbk14bruflZ837bie8/TZ3YZwTtluTkx7EAqrfvPglFTniSxCO1uVnzwhu/mE=";
local _J = table.concat(_P);
_P = nil;
local _S = _X(_D(_J));
_J = nil; _K = nil; _D = nil; _X = nil; _M = nil;
local _F = _C(_S);
_S = nil; _C = nil;
if type(_F) ~= 'function' then return end;
return _F();
end