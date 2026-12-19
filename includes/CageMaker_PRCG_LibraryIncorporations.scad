/*

 CageMaker PRCG - The Parametric Rack Cage Generator v. 0.74 (19 Dec 2026)
 --------------------------------------------------------------------------------
 Copyright © 2025-2027 by WebMaka - this file is licensed under CC BY-NC-SA 4.0.
 To view a copy of this license, visit
   https://creativecommons.org/licenses/by-nc-sa/4.0/

 Quickly create a 3D-printable object file for a rack cage for any device
 of a given size. Simply provide the device's dimensions, and optionally
 tweak a few settings, then press F6 then F7 to generate and save a STL
 file.


 For the latest version of this file, report bugs, etc., please visit my
 Github repo:

   https://github.com/WebMaka/CageMakerPRCG


 If this is useful to you, please consider donating and/or subscribing to my
 Patreon. I fund my projects entirely out-of-pocket, and any additional
 funding will help.

   https://ko-fi.com/webmaka
   https://thanks.dev/webmaka
   https://patreon.com/webmaka

*/



/*

    Library incorporations for special features

*/



/*
  Keystone Module library 1.0 (2019-11-25) for OpenSCAD
  Author: @grauerfuchs
  Licensed under CC BY-SA https://creativecommons.org/use-remix/cc-licenses/#by-sa  
*/

// Keystone receptacle generation
//
// Based on the Keystone Module library 1.0 (2019-11-25) for OpenSCAD
// Created by @grauerfuchs
// Originally posted at
//    https://github.com/grauerfuchs/OpenSCAD_Libs/blob/master/keystone.scad
// Licensed under CC BY-SA
//    https://creativecommons.org/use-remix/cc-licenses/#by-sa  
//
// Test solids
//translate([9.5, -11, 0]) rotate([0, 0, 90]) keystone_Module();
//translate([9.5, -11, 0]) rotate([0, 0, 90]) keystone_Receptacle();
//
// Create a receptacle block to hold a single keystone module
module keystone_Receptacle()
{
   translate([0, 0, 0])   
        difference()
        {
            cube([27, 19, 11]);
            keystone_Module();
        }
}

// Create a keystone module jack object for object subtraction
module keystone_Module()
{
    translate([2, 2, 0])
        union()
        {
            // Jack face
            translate([1.75, 0, -0.001])
                cube([16.5, 15, 10.001]); // A little over to ensure the pre-render is clean
            // Jack back
            translate([1.75, 0, 8])
                cube([19.5, 15, 3.001]); // A little over to ensure the pre-render is clean
            // Clip catches
            translate([0, 0, 5.5])
                cube([23, 15, 3.5]);
            // Fix the edge of the clip catch so you can insert a block
            translate([15, 0, 2])
                rotate([0, 40, 0])
                    cube([3, 15, 7]);
        }
}

// Place a Keystone receptacle at the given coordinates.
module place_keystone(xx, yy, zz)
{
    translate([xx, yy, zz])
        rotate ([0, 0, 90])
            translate([-13.5, -9.5, 0])
                keystone_Module();
}


/*
  The Belfry OpenScad Library, v2.0
  Github: https://github.com/BelfrySCAD/BOSL2
  Licensed under BSD 2-Clause License

	IMPORTANT NOTE:
	This code was added to CageMaker PRCG instead of simply incorporating the BOSL2
	libraries for the sake of making CageMaker PRCG completely dependency-free. The
	code taken from BOSL2 is strictly for the sake of making it possible to use
	strings to manipulate CageMaker PRCG features that use lists, as OpenSCAD does
	not provide straightforward methods of manipulating lists of arbitrary size and
	contents through the Customzier.

*/

// Constant: NAN
NAN = acos(2);



// Type Checking

// Function: is_str()
function is_str(x) = is_string(x);

// Function: is_digit()
function is_digit(s) =
    assert(is_string(s))
    s==""? false :
    len(s)>1? all([for (v=s) is_digit(v)]) :
    let(v = ord(s[0])) (v>=ord("0") && v<=ord("9"));

// Function: is_func()
function is_func(x) = version_num()>20210000 && is_function(x);

// Function: is_int()
function is_int(n) = is_finite(n) && n == round(n);
function is_integer(n) = is_finite(n) && n == round(n);

// Function: is_nan()
function is_nan(x) = !is_list(x) && (x!=x);

// Function: is_finite()
function is_finite(x) = is_num(x) && !is_nan(0*x);



// String Case Manipulation

// Function: downcase()
function downcase(str) =
    assert(is_string(str))
    chr([for(char=str) let(code=ord(char)) code>=65 && code<=90 ? code+32 : code]);



// String comparison

// Function: all()
function all(l, func) =
    assert(is_list(l), "The input is not a list.")
    assert(func==undef || is_func(func))
    is_func(func)
      ? _all_func(l, func)
      : _all_bool(l);

function _all_func(l, func, i=0, out=true) =
    i >= len(l) || !out? out :
    _all_func(l, func, i=i+1, out=out && func(l[i]));

function _all_bool(l, i=0, out=true) =
    i >= len(l) || !out? out :
    _all_bool(l, i=i+1, out=out && l[i]);



// String Type conversion

// Function: parse_int()
function parse_int(str,base=10) =
    assert(is_int(base) && base>=2 && base<=16, "\nbase must be an integer from 2 to 16.")
    str==undef ? undef
  : assert(is_str(str))
    len(str)==0 ? 0
  : let(str=downcase(str))
    str[0] == "-" ? -_parse_int_recurse(substr(str,1),base,len(str)-2)
  : str[0] == "+" ?  _parse_int_recurse(substr(str,1),base,len(str)-2)
  : _parse_int_recurse(str,base,len(str)-1);

function _parse_int_recurse(str,base,i) =
    i<0 ? NAN :
    let(
        digit = search(str[i],"0123456789abcdef"),
        last_digit = digit == [] || digit[0] >= base ? (0/0) : digit[0]
    ) i==0 ? last_digit :
    _parse_int_recurse(str,base,i-1)*base + last_digit;

// Function: parse_float()
function parse_float(str) =
    str==undef ? undef
  : assert(is_str(str))
    str=="" ? 0
  : let(
        negative = str[0]=="-",
        body = negative || str[0]=="+" ? substr(str,1) : str,
        esplit = str_split(body,"eE"),
        dsplit = str_split(esplit[0],"."),
        whole = dsplit[0],
        frac = len(dsplit)==2 ? dsplit[1] : "",
        exponent = len(esplit)==2 ? esplit[1] : "0"
    )
    len(esplit)>2 || len(dsplit)>2 || exponent=="" ||
    (whole=="" && frac=="") ||
    (whole!="" && !is_digit(whole)) || (frac!="" && !is_digit(frac)) ? NAN :
    (negative ? -1 : 1) *
        (parse_int(whole) + parse_int(frac)/pow(10,len(frac))) * pow(10,parse_int(exponent));



// List comparison

// Function: is_homogeneous()
function is_homogeneous(l, depth=10) =
    !is_list(l) || l==[] ? false :
    let( l0=l[0] )
    [] == [for(i=[1:1:len(l)-1]) if( ! _same_type(l[i],l0, depth+1) )  0 ];

function is_homogenous(l, depth=10) = is_homogeneous(l, depth);

function _same_type(a,b, depth) = 
    (depth==0) ||
    (is_undef(a) && is_undef(b)) ||
    (is_bool(a) && is_bool(b)) ||
    (is_num(a) && is_num(b)) ||
    (is_string(a) && is_string(b)) ||
    (is_list(a) && is_list(b) && len(a)==len(b) 
          && []==[for(i=idx(a)) if( ! _same_type(a[i],b[i],depth-1) ) 0] ); 

// Function: in_list()
function in_list(val,list,idx) = 
    assert(is_list(list),"Input is not a list")
    assert(is_undef(idx) || is_finite(idx), "Invalid idx value.")
    let( firsthit = search([val], list, num_returns_per_match=1, index_col_num=idx)[0] )
    firsthit==[] ? false
    : is_undef(idx) && val==list[firsthit] ? true
    : is_def(idx) && val==list[firsthit][idx] ? true
    // first hit was found but didn't match, so try again with all hits
    : let ( allhits = search([val], list, 0, idx)[0])
      is_undef(idx) ? [for(hit=allhits) if (list[hit]==val) 1] != []
    : [for(hit=allhits) if (list[hit][idx]==val) 1] != [];



// List Manipulation

// Function: flatten()
function flatten(l) =
    !is_list(l)? l :
    [for (a=l) if (is_list(a)) (each a) else a];

// Function: list_shape()
function list_shape(v, depth=undef) =
    assert( is_undef(depth) || ( is_finite(depth) && depth>=0 ), "Invalid depth.")
    ! is_list(v) ? 0 :
    (depth == undef)
    ?   concat([len(v)], _list_shape_recurse(v))
    :   (depth == 0)
        ?  len(v)
        :  let( dimlist = _list_shape_recurse(v))
           (depth > len(dimlist))? 0 : dimlist[depth-1] ;

function _list_shape_recurse(v) =
    let( alen = [for(vi=v) is_list(vi) ? len(vi): -1] )
    v==[] || max(alen)==-1 ? [] :
    let( add = max(alen)!=min(alen) ? undef : alen[0] ) 
    concat( add, _list_shape_recurse(flatten(v)));

// Sort a vector of scalar values with the native comparison operator
// all elements should have the same type.
function _sort_scalars(arr) =
    len(arr)<=1 ? arr : 
    let(
        pivot   = arr[floor(len(arr)/2)],
        lesser  = [ for (y = arr) if (y  < pivot) y ],
        equal   = [ for (y = arr) if (y == pivot) y ],
        greater = [ for (y = arr) if (y  > pivot) y ]
    ) 
    concat( _sort_scalars(lesser), equal, _sort_scalars(greater) );

// Function: sort()
function sort(list, idx=undef) = 
    assert(is_list(list)||is_string(list), "Invalid input." )
    is_string(list)? chr(sort([for (x = list) ord(x)])) :
    !is_list(list) || len(list)<=1 ? list :
    is_homogeneous(list,1)
    ?   let(size = list_shape(list[0]))
        size==0 ?         _sort_scalars(list)
        : len(size)!=1 ?  _sort_general(list,idx)  
        : is_undef(idx) ? _sort_vectors(list)
        : assert( _valid_idx(idx) , "Invalid indices.")
          _sort_vectors(list,[for(i=idx) i])        
    : _sort_general(list,idx);



// String Manipulation

// Function: substr()
function substr(str, pos=0, len=undef) =
    assert(is_string(str))
    is_list(pos) ? _substr(str, pos[0], pos[1]-pos[0]+1) 
  : len == undef ? _substr(str, pos, len(str)-pos) 
                 : _substr(str,pos,len);

function _substr(str,pos,len) =
    assert(pos>=0,"\npos value for substr() must be nonnegative.")
    len <= 0 || pos>=len(str) ? ""
  :
    chr([for(i=[pos:1:min(pos+len-1,len(str)-1)]) ord(str[i])]);

// Function: str_split()
function str_split(str,sep,keep_nulls=true) =
    !keep_nulls ? _remove_empty_strs(str_split(str,sep,keep_nulls=true)) :
    is_list(sep) ? _str_split_recurse(str,sep,i=0,result=[]) :
    let( cutpts = concat([-1],sort(flatten(search(sep, str,0))),[len(str)]))
    [for(i=[0:len(cutpts)-2]) substr(str,cutpts[i]+1,cutpts[i+1]-cutpts[i]-1)];

function _str_split_recurse(str,sep,i,result) =
    i == len(sep) ? concat(result,[str]) :
    let(
        pos = search(sep[i], str),
        end = pos==[] ? len(str) : min(pos)
    )
    _str_split_recurse(
        substr(str,end+1),
        sep, i+1,
        concat(result, [substr(str,0,end)])
    );

function _remove_empty_strs(list) =
    list_remove(list, search([""], list,0)[0]);

// Function: str_strip()
function _str_count_leading(s,c,_i=0) =
    (_i>=len(s)||!in_list(s[_i],[each c]))? _i :
    _str_count_leading(s,c,_i=_i+1);

function _str_count_trailing(s,c,_i=0) =
    (_i>=len(s)||!in_list(s[len(s)-1-_i],[each c]))? _i :
    _str_count_trailing(s,c,_i=_i+1);

function str_strip(s,c,start,end) =
  let(
      nstart = (is_undef(start) && !end) ? true : start,
      nend = (is_undef(end) && !start) ? true : end,
      startind = nstart ? _str_count_leading(s,c) : 0,
      endind = len(s) - (nend ? _str_count_trailing(s,c) : 0)
  )
  substr(s,startind, endind-startind);

// Function: str_find()
function _is_liststr(s) = is_list(s) || is_str(s);

function str_find(str,pattern,start=undef,last=false,all=false) =
    assert(_is_liststr(str), "\nstr must be a string or list.")
    assert(_is_liststr(pattern), "\npattern must be a string or list.")
    assert(!all || is_undef(start), "\nCannot combine start with all=true.")
    all? _str_find_all(str,pattern) :
    let( start = first_defined([start,last?len(str)-len(pattern):0]) )
    len(pattern)==0? start :
    last? _str_find_last(str,pattern,start) :
    _str_find_first(str,pattern,len(str)-len(pattern),start);

function _str_find_first(str,pattern,max_sindex,sindex) =
    sindex<=max_sindex && !substr_match(str,sindex, pattern)?
        _str_find_first(str,pattern,max_sindex,sindex+1) :
        (sindex <= max_sindex ? sindex : undef);

function _str_find_last(str,pattern,sindex) =
    sindex>=0 && !substr_match(str,sindex, pattern)?
        _str_find_last(str,pattern,sindex-1) :
        (sindex >=0 ? sindex : undef);
/*
function _str_find_all(str,pattern) =
    pattern == "" ? count(len(str)) :
    [for(i=[0:1:len(str)-len(pattern)]) if (substr_match(str,i,pattern)) i];
*/
/// More efficient _str_find_all, tested about 4X-7X faster than the version prior to September 2026.
/// Improves with less occurrences of pattern in str, or if first char of pattern is sparse in str.
function _str_find_all(str, pattern) =
    let(n = len(str), m = len(pattern))
    m == 0 ? count(n)
    : m > n ? [] : let( // get candidate test positions based on OpenSCAD search()
        candidates = is_string(str) && is_string(pattern)
            ? search(pattern[0], str, num_returns_per_match=0)[0]
            : [for (i=[0:1:n-m]) if (str[i]==pattern[0]) i]
    ) is_undef(candidates) ? []
    : m==1 ? candidates
    : let(m1=m-1) [ for(p = candidates)
        if (p<=n-m && str[p+m1] == pattern[m1]) // test last char before the rest of the pattern
            if(m==2 || _substr_match_recurse(str,p+1,pattern,m1,1)) p ];

function _substr_match_recurse(str,sindex,pattern,plen,pindex=0,) =
    pindex < plen && pattern[pindex]==str[sindex]
       ? _substr_match_recurse(str,sindex+1,pattern,plen,pindex+1)
       : (pindex==plen);

// Function: str_replace()
function str_replace(str, search, replace) =
    assert(is_string(str) && is_string(search) && is_string(replace),
        "\nAll arguments of str_replace() must be strings.")
    let(sn = len(search))
    sn == 0 ? str
    : let(
        n       = len(str),
        pos_all = str_find(str, search, all=true), // all=true forces use of internal OpenSCAD search() for efficiency
        np1 = len(pos_all)
    ) np1 == 0 ? str
    : let(
        pos = [
            for (j = 0, last_end = 0;
                 j < np1;
                 last_end = (pos_all[j] >= last_end) ? pos_all[j] + sn : last_end,
                 j = j + 1)
                if (pos_all[j] >= last_end) pos_all[j]
        ],
        np = len(pos),
        rcodes = [for (c = replace) ord(c)], // manipulate a list rather than a string
        codes = [ // build out a list
            for (i = 0, mi = 0, matched = (0 < np && pos[0] == 0);
                 i < n;
                 mi      = matched ? mi + 1 : mi,
                 i       = matched ? i + sn  : i + 1,
                 matched = (mi < np && pos[mi] == i))   // uses the just-updated mi, i
                if (matched) each rcodes
                else ord(str[i])
        ]
    ) chr(codes); // quick conversion of unicode list back to a string

// Function: str_strip()
function _str_count_leading(s,c,_i=0) =
    (_i>=len(s)||!in_list(s[_i],[each c]))? _i :
    _str_count_leading(s,c,_i=_i+1);

function _str_count_trailing(s,c,_i=0) =
    (_i>=len(s)||!in_list(s[len(s)-1-_i],[each c]))? _i :
    _str_count_trailing(s,c,_i=_i+1);

function str_strip(s,c,start,end) =
  let(
      nstart = (is_undef(start) && !end) ? true : start,
      nend = (is_undef(end) && !start) ? true : end,
      startind = nstart ? _str_count_leading(s,c) : 0,
      endind = len(s) - (nend ? _str_count_trailing(s,c) : 0)
  )
  substr(s,startind, endind-startind);



// END!