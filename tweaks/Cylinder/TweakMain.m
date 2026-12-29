#import "../TweakABI.h"
#include <math.h>

// Static per-column perspective from b0ce531. The 90 degree preview setting
// corresponds to the original 0.24 radian curve and 18 point depth.
CATransform3D LaraCylinderEffect(double rotation, bool reverse, double x) {
    x = fmax(-1.25, fmin(x, 1.25));
    double strength = rotation / 90;
    double angle = (reverse ? 1 : -1) * 0.18 * strength * x;
    // Keep icons close to their normal size; the old curve shrank them and
    // pushed them away from the screen too hard.
    double scale = fmax(0.96, 1 - 0.018 * x * x);
    double c = cos(angle) * scale, s = sin(angle) * scale;
    return (CATransform3D){
        .m11 = c, .m13 = -s, .m22 = scale, .m31 = s, .m33 = c,
        .m34 = -1.0 / 2200, .m43 = -7 * strength * x * x, .m44 = 1
    };
}
