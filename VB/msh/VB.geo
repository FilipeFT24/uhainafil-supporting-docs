lambda = 2.1975268650517700841362511710031;
La     = 2*lambda;
Lg     = 2*lambda;
dx     = 2*lambda;
xw1    =  0.00-(La+Lg+dx);
xe1    = 15.25+(dx+La);
xw2    = xw1+La+Lg;
xe2    = xe1-La;
dX     = xe1-xw1;
dXo2   = dX/2;
yc     = 13.72;
ys     = yc-dXo2;
yn     = yc+dXo2;
dY     = yn-ys;
np_pwl = 3;
//     = 3;                    
//     = 10;                     // east - numb. of points per wavelength
//     = 20;
//     = 30;
//     = 40;
//     = 50;
ne     = 2*np_pwl-1;
nw     = 2*ne-1;                 // west - numb. of points per wavelength
lce    = (xe1-xe2)/(ne-1);       // east - lc
lcw    = (xw2-xw1)/(nw-1);       // west - lc
n1     = Round((xe2-xw2)/lcw)+1; // curves = 2, 5, 13
n2e    = Round(dY/2/lce)+1;      // curves = 9, 12
n2w    = Round(dY/2/lcw)+1;      // curves = 8, 11
n3e    = 2*n2e-1;                // curves = 10
n3w    = 2*n2w-1;                // curves = 7

Point(1)  = {xw1, ys, 0, lcw};
Point(2)  = {xw2, ys, 0, lcw};
Point(3)  = {xe2, ys, 0, lce};
Point(4)  = {xe1, ys, 0, lce};
Point(5)  = {xw1, yn, 0, lcw};
Point(6)  = {xw2, yn, 0, lcw};
Point(7)  = {xe2, yn, 0, lce};
Point(8)  = {xe1, yn, 0, lce};
Point(9)  = {xw2, yc, 0, lcw};
Point(10) = {xe2, yc, 0, lce};
Line(1)  = {1, 2};
Line(2)  = {2, 3};
Line(3)  = {3, 4};
Line(4)  = {5, 6};
Line(5)  = {6, 7};
Line(6)  = {7, 8};
Line(7)  = {1, 5};
Line(10) = {4, 8};
Line(8)  = {2, 9};
Line(11) = {9, 6};
Line(9)  = {3, 10};
Line(12) = {10, 7};
Line(13) = {9, 10};
Curve Loop(1) = { 1,  8,  11,  -4, -7}; Plane Surface(1) = {1};
Curve Loop(2) = { 2,  9, -13,  -8};     Plane Surface(2) = {2};
Curve Loop(3) = { 3, 10,  -6, -12, -9}; Plane Surface(3) = {3};
Curve Loop(4) = {13, 12,  -5, -11};     Plane Surface(4) = {4};
Transfinite Curve {1, 4}     = nw  Using Progression 1; // west
Transfinite Curve {7}        = n3w Using Progression 1; // =
Transfinite Curve {2, 5, 13} = n1  Using Progression 1; // center
Transfinite Curve {8, 11}    = n2w Using Progression 1; // =
Transfinite Curve {3, 6}     = ne  Using Progression 1; // east
Transfinite Curve {10}       = n3e Using Progression 1; // =
Transfinite Curve {9, 12}    = n2e Using Progression 1; // =
Transfinite Surface {1} = {1, 2, 6, 5};
Transfinite Surface {3} = {3, 4, 8, 7};
Periodic Curve {4, 5, 6} = {1, 2, 3} Translate {0, dY, 0};
Periodic Surface {4} = {2} Affine {1, 0, 0, 0, 0, -1, 0, 2*yc, 0, 0, 1, 0, 0, 0, 0, 1};
// Recombine Surface {1, 3};