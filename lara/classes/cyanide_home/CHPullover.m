//
//  CHPullover.m
//  lara-f2 — Pullover Lite: swipe from a screen edge to pull over a panel
//  with up to 4 chosen apps. Apps open in the foreground. Left-handed mode
//  puts the panel on the right edge. No bottom dot or handle.
//
//  Runs in SpringBoard through lara's existing RemoteCall session.
//

#import "CHome.h"
#import "CHInternal.h"
#import <UIKit/UIKit.h>
#import <math.h>
#import <stdio.h>
#import <string.h>

static uint64_t ch_pl_make_invocation(uint64_t target, const char *selName,
                                      const void *arg, size_t argSize)
{
    if (!r_is_objc_ptr(target) || !selName) return 0;
    uint64_t sel = r_sel(selName);
    if (!sel) return 0;
    uint64_t sig = r_msg2_main(target, "methodSignatureForSelector:", sel, 0, 0, 0);
    uint64_t NSInvocation = r_class("NSInvocation");
    uint64_t inv = (r_is_objc_ptr(NSInvocation) && r_is_objc_ptr(sig))
        ? r_msg2_main(NSInvocation, "invocationWithMethodSignature:", sig, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(inv)) return 0;
    r_msg2_main(inv, "setTarget:", target, 0, 0, 0);
    r_msg2_main(inv, "setSelector:", sel, 0, 0, 0);
    if (arg && argSize > 0) {
        uint64_t buf = r_dlsym_call(R_TIMEOUT, "malloc", argSize, 0, 0, 0, 0, 0, 0, 0);
        if (buf) {
            ch_remote_write(buf, arg, argSize);
            r_msg2_main(inv, "setArgument:atIndex:", buf, 2, 0, 0);
            r_free(buf);
        }
    }
    r_msg2_main(inv, "retainArguments", 0, 0, 0, 0);
    return inv;
}

static uint64_t ch_pl_bool_invocation(uint64_t target, const char *selName, bool value)
{
    uint8_t b = value ? 1 : 0;
    return ch_pl_make_invocation(target, selName, &b, sizeof(b));
}

static uint64_t ch_pl_object_invocation(uint64_t target, const char *selName, uint64_t object)
{
    return ch_pl_make_invocation(target, selName, &object, sizeof(object));
}

static void ch_pl_retain_action(uint64_t owner, uint64_t target)
{
    if (!r_is_objc_ptr(owner) || !r_is_objc_ptr(target)) return;
    uint64_t key = r_sel("chPulloverActionTargets");
    if (!key) return;
    uint64_t arr = r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject",
                                owner, key, 0, 0, 0, 0, 0, 0);
    if (!r_is_objc_ptr(arr)) {
        uint64_t NSMutableArray = r_class("NSMutableArray");
        arr = r_is_objc_ptr(NSMutableArray)
            ? r_msg2_main(NSMutableArray, "array", 0, 0, 0, 0) : 0;
        if (!r_is_objc_ptr(arr)) return;
        r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                     owner, key, arr, 1, 0, 0, 0, 0);
    }
    r_msg2_main(arr, "addObject:", target, 0, 0, 0);
}

static void ch_pl_add_action(uint64_t control, uint64_t inv)
{
    if (!r_is_objc_ptr(control) || !r_is_objc_ptr(inv)) return;
    uint64_t invokeSel = r_sel("invoke");
    if (!invokeSel) return;
    r_msg2_main(control, "addTarget:action:forControlEvents:",
                inv, invokeSel, 64 /* UIControlEventTouchUpInside */, 0);
    ch_pl_retain_action(control, inv);
}

static void ch_pl_send_double(uint64_t obj, const char *selName, double v)
{
    if (!r_is_objc_ptr(obj)) return;
    r_msg2_main_raw(obj, selName, &v, sizeof(v), NULL, 0, NULL, 0, NULL, 0);
}

static void ch_pl_set_frame(uint64_t view, double x, double y, double w, double h)
{
    double rect[4] = { x, y, w, h };
    r_msg2_main_raw(view, "setFrame:", rect, sizeof(rect), NULL, 0, NULL, 0, NULL, 0);
}

static uint64_t ch_pl_window_scene(uint64_t app)
{
    uint64_t win = r_is_objc_ptr(app) ? r_msg2_main(app, "keyWindow", 0, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(win)) {
        uint64_t wins = r_is_objc_ptr(app) ? r_msg2_main(app, "windows", 0, 0, 0, 0) : 0;
        uint64_t count = r_is_objc_ptr(wins) ? r_msg2_main(wins, "count", 0, 0, 0, 0) : 0;
        if (count > 0 && count < 64)
            win = r_msg2_main(wins, "objectAtIndex:", 0, 0, 0, 0);
    }
    return r_is_objc_ptr(win) ? r_msg2_main(win, "windowScene", 0, 0, 0, 0) : 0;
}

static uint64_t ch_pl_make_window(uint64_t scene, double level)
{
    uint64_t UIWindow = r_class("UIWindow");
    uint64_t alloc = r_is_objc_ptr(UIWindow) ? r_msg2_main(UIWindow, "alloc", 0, 0, 0, 0) : 0;
    uint64_t win = (r_is_objc_ptr(alloc) && r_is_objc_ptr(scene))
        ? r_msg2_main(alloc, "initWithWindowScene:", scene, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(win)) return 0;
    ch_pl_send_double(win, "setWindowLevel:", level);
    uint64_t UIColor = r_class("UIColor");
    uint64_t clear = r_is_objc_ptr(UIColor) ? r_msg2_main(UIColor, "clearColor", 0, 0, 0, 0) : 0;
    if (r_is_objc_ptr(clear)) r_msg2_main(win, "setBackgroundColor:", clear, 0, 0, 0);
    if (r_responds_main(win, "setOpaque:")) r_msg2_main(win, "setOpaque:", 0, 0, 0, 0);
    r_msg2_main(win, "setUserInteractionEnabled:", 1, 0, 0, 0);
    return win;
}

static uint64_t ch_pl_color(double white, double alpha)
{
    uint64_t UIColor = r_class("UIColor");
    if (!r_is_objc_ptr(UIColor)) return 0;
    return r_msg2_main_raw(UIColor, "colorWithWhite:alpha:",
                           &white, sizeof(white), &alpha, sizeof(alpha),
                           NULL, 0, NULL, 0);
}

static void ch_pl_forget_cached(uint64_t app, const char *keyName)
{
    uint64_t key = r_sel(keyName);
    if (!r_is_objc_ptr(app) || !key) return;
    uint64_t old = r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject",
                                app, key, 0, 0, 0, 0, 0, 0);
    if (r_is_objc_ptr(old)) {
        r_msg2_main(old, "setHidden:", 1, 0, 0, 0);
        r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                     app, key, 0, 1, 0, 0, 0, 0);
    }
}

bool ch_pullover_stop(void)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    if (!r_is_objc_ptr(app)) return false;
    ch_pl_forget_cached(app, "chPulloverEdgeWindow");
    ch_pl_forget_cached(app, "chPulloverPanelWindow");
    ch_logf("[PULLOVER] stopped\n");
    return true;
}

bool ch_pullover_apply(const char *spec, bool leftHanded)
{
    uint64_t UIApplication = r_class("UIApplication");
    uint64_t app = r_is_objc_ptr(UIApplication)
        ? r_msg2_main(UIApplication, "sharedApplication", 0, 0, 0, 0) : 0;
    uint64_t scene = r_is_objc_ptr(app) ? ch_pl_window_scene(app) : 0;
    if (!r_is_objc_ptr(app) || !r_is_objc_ptr(scene)) {
        ch_logf("[PULLOVER] SpringBoard app/window scene unavailable\n");
        return false;
    }
    ch_pl_forget_cached(app, "chPulloverEdgeWindow");
    ch_pl_forget_cached(app, "chPulloverPanelWindow");

    CGRect bounds = UIScreen.mainScreen.bounds;
    double sw = bounds.size.width;
    double sh = bounds.size.height;
    if (!isfinite(sw) || sw < 200.0 || sw > 2000.0) sw = 390.0;
    if (!isfinite(sh) || sh < 200.0 || sh > 3000.0) sh = 844.0;

    // Parse up to 4 apps: each line "bundleId|displayName".
    char bids[4][160] = {0};
    char names[4][80] = {0};
    int count = 0;
    if (spec && *spec) {
        char copy[2048];
        snprintf(copy, sizeof(copy), "%s", spec);
        char *line = strtok(copy, "\n");
        while (line && count < 4) {
            char *bar = strchr(line, '|');
            if (bar) {
                *bar = '\0';
                snprintf(bids[count], sizeof(bids[count]), "%s", line);
                snprintf(names[count], sizeof(names[count]), "%s", bar + 1);
            } else {
                snprintf(bids[count], sizeof(bids[count]), "%s", line);
                snprintf(names[count], sizeof(names[count]), "%s", line);
            }
            if (bids[count][0]) count++;
            line = strtok(NULL, "\n");
        }
    }
    if (count <= 0) {
        ch_logf("[PULLOVER] no apps configured\n");
        return false;
    }

    bool panelOnRight = leftHanded;

    // --- Panel window (hidden until the edge gesture asks for it). ---
    uint64_t panelWin = ch_pl_make_window(scene, 1000000.0);
    if (!r_is_objc_ptr(panelWin)) {
        ch_logf("[PULLOVER] panel UIWindow failed\n");
        return false;
    }
    ch_pl_set_frame(panelWin, 0.0, 0.0, sw, sh);
    uint64_t hideInv = ch_pl_bool_invocation(panelWin, "setHidden:", true);

    uint64_t UIButton = r_class("UIButton");
    uint64_t dim = r_is_objc_ptr(UIButton)
        ? r_msg2_main(UIButton, "buttonWithType:", 0, 0, 0, 0) : 0;
    if (r_is_objc_ptr(dim)) {
        ch_pl_set_frame(dim, 0.0, 0.0, sw, sh);
        uint64_t dimColor = ch_pl_color(0.0, 0.30);
        if (r_is_objc_ptr(dimColor)) r_msg2_main(dim, "setBackgroundColor:", dimColor, 0, 0, 0);
        r_msg2_main(dim, "addTarget:action:forControlEvents:",
                    hideInv, r_sel("invoke"), 64, 0);
        ch_pl_retain_action(dim, hideInv);
        r_msg2_main(panelWin, "addSubview:", dim, 0, 0, 0);
    }

    double panelW = sw * 0.78;
    if (panelW > 310.0) panelW = 310.0;
    if (panelW < 220.0) panelW = fmax(sw - 32.0, 180.0);
    double panelH = 54.0 + (double)count * 64.0 + 6.0;
    double panelX = panelOnRight ? (sw - panelW - 8.0) : 8.0;
    double panelY = fmax(80.0, (sh - panelH) / 2.0);

    uint64_t panel = r_msg2_main(r_class("UIView"), "new", 0, 0, 0, 0);
    if (!r_is_objc_ptr(panel)) {
        r_msg2_main(panelWin, "setHidden:", 1, 0, 0, 0);
        ch_logf("[PULLOVER] panel view failed\n");
        return false;
    }
    ch_pl_set_frame(panel, panelX, panelY, panelW, panelH);
    uint64_t bgColor = ch_pl_color(0.08, 0.94);
    if (r_is_objc_ptr(bgColor)) r_msg2_main(panel, "setBackgroundColor:", bgColor, 0, 0, 0);
    r_msg2_main(panel, "setClipsToBounds:", 1, 0, 0, 0);
    uint64_t panelLayer = r_msg2_main(panel, "layer", 0, 0, 0, 0);
    if (r_is_objc_ptr(panelLayer)) {
        ch_pl_send_double(panelLayer, "setCornerRadius:", 22.0);
        r_msg2_main(panelLayer, "setMasksToBounds:", 1, 0, 0, 0);
    }

    // Small title label.
    uint64_t UILabel = r_class("UILabel");
    uint64_t label = r_is_objc_ptr(UILabel)
        ? r_msg2_main(r_msg2_main(UILabel, "alloc", 0, 0, 0, 0), "init", 0, 0, 0, 0) : 0;
    if (r_is_objc_ptr(label)) {
        ch_pl_set_frame(label, 16.0, 12.0, panelW - 32.0, 28.0);
        uint64_t title = r_nsstr_retained("Pullover");
        if (r_is_objc_ptr(title)) {
            r_msg2_main(label, "setText:", title, 0, 0, 0);
            r_msg2_main(title, "release", 0, 0, 0, 0);
        }
        uint64_t white = ch_pl_color(1.0, 0.9);
        if (r_is_objc_ptr(white)) r_msg2_main(label, "setTextColor:", white, 0, 0, 0);
        r_msg2_main(panel, "addSubview:", label, 0, 0, 0);
    }

    uint64_t LSCls = r_class("LSApplicationWorkspace");
    uint64_t workspace = (r_is_objc_ptr(LSCls) && r_responds_main(LSCls, "defaultWorkspace"))
        ? r_msg2_main(LSCls, "defaultWorkspace", 0, 0, 0, 0) : 0;
    bool canOpen = r_is_objc_ptr(workspace) && r_responds_main(workspace, "openApplicationWithBundleID:");
    if (!canOpen) ch_logf("[PULLOVER] LSApplicationWorkspace open unavailable\n");

    for (int i = 0; i < count; i++) {
        uint64_t btn = r_is_objc_ptr(UIButton)
            ? r_msg2_main(UIButton, "buttonWithType:", 0, 0, 0, 0) : 0;
        if (!r_is_objc_ptr(btn)) continue;
        ch_pl_set_frame(btn, 12.0, 48.0 + (double)i * 64.0, panelW - 24.0, 56.0);
        uint64_t nameObj = r_nsstr_retained(names[i]);
        if (r_is_objc_ptr(nameObj)) {
            r_msg2_main(btn, "setTitle:forState:", nameObj, 0, 0, 0);
            r_msg2_main(nameObj, "release", 0, 0, 0, 0);
        }
        uint64_t white = ch_pl_color(1.0, 1.0);
        if (r_is_objc_ptr(white)) r_msg2_main(btn, "setTitleColor:forState:", white, 0, 0, 0);
        uint64_t btnBg = ch_pl_color(1.0, 0.14);
        if (r_is_objc_ptr(btnBg)) r_msg2_main(btn, "setBackgroundColor:", btnBg, 0, 0, 0);
        r_msg2_main(btn, "setClipsToBounds:", 1, 0, 0, 0);
        uint64_t btnLayer = r_msg2_main(btn, "layer", 0, 0, 0, 0);
        if (r_is_objc_ptr(btnLayer)) {
            ch_pl_send_double(btnLayer, "setCornerRadius:", 14.0);
            r_msg2_main(btnLayer, "setMasksToBounds:", 1, 0, 0, 0);
        }
        // Tap hides the panel, then opens the app.
        if (r_is_objc_ptr(hideInv)) ch_pl_add_action(btn, hideInv);
        if (canOpen) {
            uint64_t bidObj = r_nsstr_retained(bids[i]);
            if (r_is_objc_ptr(bidObj)) {
                uint64_t openInv = ch_pl_object_invocation(
                    workspace, "openApplicationWithBundleID:", bidObj);
                r_msg2_main(bidObj, "release", 0, 0, 0, 0);
                if (r_is_objc_ptr(openInv)) ch_pl_add_action(btn, openInv);
            }
        }
        r_msg2_main(panel, "addSubview:", btn, 0, 0, 0);
    }

    r_msg2_main(panelWin, "addSubview:", panel, 0, 0, 0);
    r_msg2_main(panelWin, "setHidden:", 1, 0, 0, 0);

    // --- Thin edge strip that catches the edge swipe and reveals the panel. ---
    uint64_t edgeWin = ch_pl_make_window(scene, 1000.0);
    if (!r_is_objc_ptr(edgeWin)) {
        ch_logf("[PULLOVER] edge UIWindow failed\n");
        r_msg2_main(panelWin, "setHidden:", 1, 0, 0, 0);
        return false;
    }
    double edgeW = 16.0;
    double edgeX = panelOnRight ? (sw - edgeW) : 0.0;
    double edgeInset = 88.0;
    ch_pl_set_frame(edgeWin, edgeX, edgeInset, edgeW, fmax(120.0, sh - edgeInset * 2.0));

    uint64_t edgeView = r_msg2_main(r_class("UIView"), "new", 0, 0, 0, 0);
    if (r_is_objc_ptr(edgeView)) {
        ch_pl_set_frame(edgeView, 0.0, 0.0, edgeW, fmax(120.0, sh - edgeInset * 2.0));
        r_msg2_main(edgeView, "setUserInteractionEnabled:", 1, 0, 0, 0);
        uint64_t clear = ch_pl_color(0.0, 0.0);
        if (r_is_objc_ptr(clear)) r_msg2_main(edgeView, "setBackgroundColor:", clear, 0, 0, 0);

        uint64_t showInv = ch_pl_bool_invocation(panelWin, "setHidden:", false);
        uint64_t invokeSel = r_sel("invoke");
        uint64_t UIScreenEdgePan = r_class("UIScreenEdgePanGestureRecognizer");
        uint64_t alloc = r_is_objc_ptr(UIScreenEdgePan)
            ? r_msg2_main(UIScreenEdgePan, "alloc", 0, 0, 0, 0) : 0;
        uint64_t gr = (r_is_objc_ptr(alloc) && r_is_objc_ptr(showInv) && invokeSel)
            ? r_msg2_main(alloc, "initWithTarget:action:", showInv, invokeSel, 0, 0) : 0;
        if (r_is_objc_ptr(gr)) {
            r_msg2_main(gr, "setEdges:", panelOnRight ? 8 /* right */ : 2 /* left */, 0, 0, 0);
            r_msg2_main(edgeView, "addGestureRecognizer:", gr, 0, 0, 0);
            ch_pl_retain_action(edgeView, showInv);
        } else {
            ch_logf("[PULLOVER] edge gesture recognizer unavailable\n");
        }
        r_msg2_main(edgeWin, "addSubview:", edgeView, 0, 0, 0);
    }

    r_msg2_main(edgeWin, "setHidden:", 0, 0, 0, 0);
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                 app, r_sel("chPulloverEdgeWindow"), edgeWin, 1, 0, 0, 0, 0);
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                 app, r_sel("chPulloverPanelWindow"), panelWin, 1, 0, 0, 0, 0);
    ch_logf("[PULLOVER] applied apps=%d side=%s edgeWin=0x%llx panelWin=0x%llx open=%d\n",
            count, panelOnRight ? "right" : "left", edgeWin, panelWin, canOpen ? 1 : 0);
    return true;
}

void ch_pullover_forget(void)
{
    /* No cached SpringBoard pointers: state lives in associated objects. */
}
