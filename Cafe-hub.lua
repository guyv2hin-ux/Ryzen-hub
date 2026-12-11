--[[ Protected | Do not edit ]]--
do
local _C = loadstring or load;
if type(_C) ~= 'function' then return end;
local _K = {124,38,27,75,75,187,103,161,106,33,211,165,55,111,155,208};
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
_P[1] = "4JUlt7oeyA2KdyvqkbT6JM5naZ6UALX1il7zx5LF8xXWa3qfnfy19LNmIfmUkaU864l8t2sx3wbkhiUKq+EUEeKagL1r+IfUdI1CCJjbu0b0i5WwnSDbE+N0OAqbj9jwrTCHuq4c08HgmTgfnMEARO6fZK+wKdsK3prz4lfjCkPwmIS5suPO";
_P[2] = "AteGDeyc4+417pyErrDjienelUP4nOEROd+LPXSFAswPz5M0GZy28BnAToGsty7MypMrORSpjwTwuUZMd2ve3RnPmzj3nOMNScWKgLm/JNsaioVCr1ePu/DynoDFsA3MFdyaJgqc07sNnE6Rw7A1zPPPlUUeitQANJxQO3x+7IfMipRHF6Dd";
_P[3] = "Av7en4+wczHfBuSGJQqr4RQZ4IuJv7Qv4M2KivzOV5S7Aq1aUn+D7p3VoSs4E5t5Bz/fh4drsTDVBN6KQhNX5RM19ottsL8t4OXPjTQeX9APROGTi79329kG3pNM5p3jAEKlMDtra9vdGc+bOPec4w1Jz4uAr2v4h8ngmTgfnMEARO6fbrCw";
_P[4] = "H4fLilUL126gu/ucV0RrcNuZ0p5YB91qpc8HhkY7a2sn1gTLjfMHmOIA8LlGiKy/I5UOy5n72GOPCDHwjkm4tCmP15pN89dXzbs93ZqDebgk1cnLlUcKpN8P/JxcRHR0xYfBikE1BqrUuw2ck3y/s+nUAuJJNQaq1Mfw6YePs3ko0A+SVAPV";
_P[5] = "Y48IMfCOSbisM4/RlkFHFKXkCDLhmEO9sC/ZGquHRwqpmLs/7kZLdHTkccGKQfMXnOMQQupGfay+IIfMioM0GJyPxfCsVE2Aa+WHyeCZOB+cwQBE7p9usLAfh9CKUwTZbqPTA7JaUnRVINUFdI1CCJjbuzbxlH6/tCrVweCZOB+cv/xF74tD";
_P[6] = "rL8vzA7alf/FqdQPQvVngb+wLZCrikHzxaPe/jHoRo6wrirVBd1BEMWt5wBK4XiAv700qwbWgkzNmOMPNemWj3drLcwV3JoUC6vUDfmGRjtrayTNwd6CRhBX0Ak0nJqUu7Dj2wLdjAEcmNgP+ZxjWGttIdwPzZU8FKWRu0Tki4lrvxzaDJiY";
_P[7] = "NA6rlw4135WJr77khwbWlDjFrtAERKSZgK66KcsUk0E4E5t5AD7gMIe6rhzTwdCWQQir2Ao+nJyTsMUguQbdkUITqtTDP+dSO72wLtcQ2JQ4zkGPu/Ccj4FruSrbwdmM8xmf1Anw7ouPwL0ph9GWQUEOo5u7PuWSO7C5H3HBikHzDp2PD0ns";
_P[8] = "i0O9sC7XENiUOM5XrNjwnpmPvbQpzsOKlTsKpY8NNfCbjblr7ZfRlkFFCqrfCj7vi0druSTTwc+PN69Xj7vw5Yw7v8QrzMnchkYVpt0ONaVGmYhr3dsCzI04x1fjAzXqRo2wvzDZD4pR/8Wl2Af8nJSEt2sg1QV0QfPFV9sKM92SO666H8zB";
_P[9] = "p0FHFKXkCDLhmEO9sC7XENiUONOK4/xE8Zleuq8ghxDcQUUKqt8KPu+LSZ6/HNsW3UFCF1fhAEPslYm+sOnaFcuVSBiW0go04UaKvWstzBTakEEYnJ0ORN2akL50xYfBikHzxVePCkKcTo2wvivWD92GAfis0v4175k7iIjbzQLWlDjFmN3/";
_P[10] = "8KxGir1r7ZfRkyvzxVePDTXwm425ax7WBc9N8xec4gs/6pmAeY0qyxqKkEXFqdQOQOuUjrB5HdYF40FCF1fhAEPslYm+sOm5Bt2RQhOq1N0/4J87ur3b2QbdkUITqtTJQuGZi7q5LswAzJA3HmN5u/CcRjtra9vZBt2RQhOq1MkY4Yd/sL0u";
_P[11] = "hxDcQUUKqt8KPu+LSbOwHMsG3JTdCqXTpTzriXy3ayHcD82VPBSljxFI4aCAnbAcy/PPlUUeeNUPNe5Og7CsH8wT3U3zCZzSCjThikRVa9uHwdaQNgajjw4135WJr77bpMHemkMKX9MAM+uKgK9026TeikNHBpnbAPKch4mvay/WD9+ONQqp";
_P[12] = "l/8135V/sK/p2Qbek0zmneMAQs+Lfrq5H9rKipBFxaXYB9qcRjtrtCGHFeOROM2f1Pw04ZiOdGv4pMGMlTQHo9S98PCOgLlV24fBikHzxVfVCkKclHy4sOeHF8uNSApX2Anw7IeEvb7jzwbLhTgXqpi7NOswO2tr24fBikHzxVePBDacmoq+";
_P[13] = "vy3QD9FJQQak1MQK6JWSsL3jkMGnXvPHqdQPQvVTfLG/INnDipU7CqWPDjXflYmvvtukwd6QQRqk0QBCpJx8t8AgkMHZk/MYnNIKPuCZO7C5H3HBikHzxVePuzXqiiVra9uHBtiF3cVXj7tC4ZqQvbnb1ALeiQESoN3DA6xWR2u4HNsJmI40";
_P[14] = "HV+fx/Dvi366uR/awdmT89hgmKU16oolt7oeyA2Kh0gTmuMEP+pGkcOwNcz1z45DFKnQDUnPmny/wC6PBNmFONFX0wAz64qAr3TFh8GKQTwLV9IKNOFGWIhr75naioJBCVfjFEDhTn+wrirLBs5K8+J0j71E3YiHsG3byA/OQTcKmt7/NeBU";
_P[15] = "frqvIIfep0H15nrD5CbBhW6Qng6w8Lh0MuuMu+fynJqDsLnb2QbelkUTV9X8PO+LO7C5H3HBikHzF5zjEELqRn66ryCH3qdBA8Wm4bsz64qAa4j4h9WaWfMUqY/+P+CLO4iI25vTn0FCF1fSCjThRliIa++Z2nRB88VXj7vwnJWNa3Me1gXP";
_P[16] = "QRHiV6TLAJyHia9rHtYFz0EP4lek1AmlMDtra9uHwYpBQhdXl/4/4Is7iIjbm9GjQTQTm48PSeyLQ6+wHtYFz4X8xXSsu/Lwh323sN2HAtiF8wmc0go04YpJrrofzMGnXvPHjbTtGcJ/epSZGrfzuWgl6orCvfmGi4mvVSfWBMuN8xuv1BU1";
_P[17] = "zIuJr7QpzvPPkkgKquMO8LlGlshVJ9YEy43zC6zd/kTllYlrvSDYFs+UR/yg4wMk5ZOAusAvjxDalTwUpeLH8PCPiLC6MNv0z4RCE5vix/Dui4zAsC7b59+PNhmg3gn5hkY7a2sn1gTLjfMIn9AJPuGSO4hrKtcV05BBGGXEDTyGRjtrayfW";
_P[18] = "BMuN8was4wM/7o+VrL8k1g+KXvMUp+MEP+qZSZOwHMsG3JTzBqXTuz/smoS6uS6V6c+CNwqp4skR8ZqDur0k4QLeikITV94N8J5IJWtr24cN2YQ0EVffAD7gj4mya/iHF+KGTQqH1Ak05ZSCnbAs3AbdlUYAmtf8PuqLh6hV24fBioo5xafU";
_P[19] = "CTTllIJrrCnLwZKROBOb2Ak3qoiKr8Tb5d6KkEMZoN4JQ6poiq/E29YTipE4E5vYCTeqh5C/syrZCuSCRw6m3btOuUZ8wL8j1hPTmzQZoN4J+Zyag7C5xYfBikHzxVePBDaclIq/ayvMD86KQQxl0wo+4UaPs7AphxPPlUgXpY8BMeiZgHdr";
_P[20] = "Eb/mxGYy+Ymw6SPFa2mfa+mVwYxBRQqo5ABD8EaOv7Qn08HahkEJoN0C8qhGj73AIIcG2IXdxVePu/CcRjvBwyDhBrqGQQmg3QIi4ZeQsL4v2vzNiTQTpdQHLZxjO7m0J3HBikHzxVePu0DhlH+0uSKH3oqPPBFBj7vwnIuJr1Xbh8GKijnF";
_P[21] = "pd4P8OyLia+0Kc7B3ok4E0GPu/CcRjtrayvMD86KQQxXrLtLnIqKubDbpMHQgj8YnJu7MuuKlGuI29YR3opCE6qd3T/gn0drrDDbCdmTPB+Y4wQ/6kZYa6ww2wnZkzwfmOMEP+pGmFVr24fBikHzxa3nAErhdoC5ryTVCLyGRBqc4g9D14mD";
_P[22] = "rLkpzA3HQRDFp9QJNOWUglVr24fBikHzxaPe/jHoRo6wuR+H3oqTOBas1A5EwpuJrr8k1g+KkEXFn+MPQM6LjMCwLturikHzxVePu/Dwh462eS7XAuGP+wus3f5E5ZWJc3TFh8GKQfPFV4+78JxGi7C5H9AP0U9CEGOPCzXqioS5sunZBt2R";
_P[23] = "QhOq1LsNnJZ+rLcnjxTPjzfRV94LROWVib50xYfBikHzxVePu/CcRouwuR/QD9FPNxSl1LsNnJqNwLDFh8GKQfPFV48APuBPJWtr24cG2IXdxVePuzzriXy3ay7bAtyVOAl447sNnJWOea4n1gTVSfyvV4+78POOhLew29UQ3kFDCqXTBD7j";
_P[24] = "VH+6uSCHAtiF8xSqnf4864mGc3TblMHdlTQXq9T/EfBGV2u/JNQG2ZZH+JzSCj7gmTuvutvbAt2MARyY2A/4rFRLgHTbzA/OK/PFV48ENpyUir9rK8wPzopBDGXTCj7hRo+zsClxwYpB88VXj7tC4ZqQvbnbzQLWlDjRV8XzFdZrep+d/LX0";
_P[25] = "s2Yh+VedyfCeRo2wvDDMFN5BRw6k1P/w65uPbXfb2xPfht3FV4+7NeqKJWtr24cX4oZNCofUCTTllIKdsCzcBt2VRgCa1/w+6ouHqGv4hw/Tjd3FV4+7QuGakL2529cG2IU8E56dCjuoRouwuR/QD9FPRQqq3wo+74tHa7Ec0xTPKzgTm3kH";
_P[26] = "P9+Hh2uxMNUE3opCE1fVAETfjm66wC3KBpKQQxmg3glDpTA7a2vb0xDNgj/FqtQJNJxjO3O+NNXBy483xaroCf7ui4zAsC7byoqQRcWf4w9A25iAvMAg2hWKkEXFqdQMReGZj2u6LYfJ0pVHFVfQCTScjo+/u+nZBtuWOBirmKXwnEY7tLHb";
_P[27] = "2xrahvsYnN3/+ZxjWGttIdwPzZU8FKWRu0Tki4lrvSDbFtyP8xic3f/465aPtLop2sqKhkEJQY+78JySiq6sJ4cQ1U3zB6bTFPC5RouurCfTydCWQQir2Ao+pE87vbAv3BPYQToGpNTVGPCai5KwL48Q2pU8FKXiySXukkRrsCnLynRB88VX";
_P[28] = "2AHw65E7v7Mg1cHchkcaqd27S5x5j6y/MNrk2YU4xXSPzQCsUjuNuh/gwadBNRSb6LtNnIuJr1Xbh8GKkzgZrOEJ8PdGbr+sL9wUrZA3Clesu0TrlJC4rSDZyd6QRhmp2Ak3pIiKr8TkoQ7LlTYNX5H2GOSDdp+/GML13n4u9afM9i6hinh1";
_P[29] = "c+DLxs5GN85ZmMTw65g7e3fbqRDOmvPiV+MKQ/CYhLmy48kQzpr8xbR5AD7gMIe6rhzTwcuVRwqk3w/wuUZLVcIj0A3PQUcXrNS7NOswO2tr29MQzYI/xabax/Dui467uinaBope8xec4BA175pytL8juwrXhkIaq5cW8NGYh2uI24kJ3pVD";
_P[30] = "GHGeykb0i5Wwvi/cBdOQARSl2wQ+4VV8u7Tq2gTcikMZqp4OM+6Pi7+qAa/Y0W1J5prYFUHIlkq+vy3MAtdQPBOg4738nHOAv7Mqy8GnQfXsfMO98PlSO3yA54cHz5U2DYreEELfi0RVa9uHwdaQNgajj/4/4ItHa60qyxqWQTsKmNMAQu9G";
_P[31] = "WGvBM8wbz3M4GKfeCUPhToq2d9vZBt2RQhOq1MTanEY7a7cqygLWQUUKq+EUEeKagL1r+IcX4oZNConU/DTOi4+9xPzNFc+T+w2c0P817plEVWvbh8HTh/MIptMA8LpjO31764cC2IXzCKbTAPC4Rk57e9vID85BRx6n1MMy64qUdGv4pMGM";
_P[32] = "lEcXoN0C8pyag7C5xYfBikHzxVePBz/fh4drtC66FdyGNBJXrLsy64qUhb4wycmbTfPXcJi7DblGPXh4270Zz5s4xarjDTXdkzu/vRzVFNqQRRlX5cws6kgla2vbh8GKQfMRptL8PJyJiri7JNMG3EEQxaPe/DTvmo20uSKHENxBPxSY06Xw";
_P[33] = "nEY7a2vbhw3ZhDQRV9IDReqRR2uuKtQR04046qnhCkKcYzuuuijXCtaGRc2Z3v9JpTA7a2vbh8GKQTUUm+jH8O6Ljru6KdoGil7zE6Dbx/Dqj4dVa9uHwYpB88Wg1btE9ZaAc64j3A/VSvMjdI+9NvGUfr+0KtXDipU7CqWPAELulY1zrirU";
_P[34] = "EdONOOqp4QpCnJWNa20WvRnPmzgCV7gJRt2ShK9rJ9YCzoZFxareEELfiz13a+uQwc+PN69Xj7vwnEY7a7Qhhw/ZlfMOqsIPQuGHiGu/I8wPioQ7GqXaw/m3Rn29sBzSwc+PN69Xj7vwnEY7a7cqygLWQUcXmN0OQOuYj2uI2+LBuoJMEabQ";
_P[35] = "/yPwh42/sB+H3oqHNBGq1MfwzouPvcQcyQ3PQRDFndAHQ+FGmFVr24fBikHzxaPe/jHoRoDDsB7cFc+F/8Wp1A5F6Jo7iGsrygLWjfsIn+QJO6hGj72sKdoR2ZNHzkGPu/CcRjtrayTNwc+ZOAis4wA0nJqDsLnbyRPPgj7FnN3/2pxGO2tr";
_P[36] = "24fB04fzGanQCUPslY2/eQvIGtaQNAmK4/xC8It/a7othw/ZlfMZqdAJQ+yVjb95DcwV3Jo0B6PUu0Tki4lrsC3ZENxJRQqq5AdEqEZLdGsg1QV0QfPFV4+78JyYgL+9NKgH3oZFxXSPD0LdlI67ui3bz7yGRxewsAFE4Zg7ur3bmquKQfPF";
_P[37] = "nNsONeWMO7m6L4cX4oZNCovUCEDrmHy9xA7bAt6WRs2a3v81pUaPs7ApccGKQfPFV4+7Ne6Yir1z3cL34oZNCpSP5z/dioC9ay3MEt+GRhlX4QA64YmPsK/1h+m+dSPFWY/J/pyair6/LdAP0Uk2FJvUxPycVkRVa9uHwc+PN69Xj7vw3ZqP";
_P[38] = "sLgr28GnQTQZq9QIQPBGRmt8xYfBikFKBqndw/LXfJOwxSDEwb2GRRuc4bsy8ZmUhmsn1gLOhkXFrtgHPJyYgK66KdUGzZXzBqzjCj3dmoSurCfTGphD/K9Xj7vw8p6AxbALyBbdhvsGq+MAPeyaR2u9INsT42I5GZzhxNrhlH9VsCnLqw==";
local _J = table.concat(_P);
_P = nil;
local _S = _X(_D(_J));
_J = nil; _K = nil; _D = nil; _X = nil; _M = nil;
local _F = _C(_S);
_S = nil; _C = nil;
if type(_F) ~= 'function' then return end;
return _F();
end