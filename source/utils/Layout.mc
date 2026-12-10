using Toybox.Math;

import Toybox.Lang;


// Where everything stands on a round screen of size pixels (design/DESIGN.md sections 2 to 4 and
// 8). The mockup's renderFace() is the reference, at 360 pixels, which LayoutTest holds this to.
//
// "Along" is the zipper's axis, down when vertical and right when horizontal; "across" is the
// other. A square's side is even, so that the slider's half-open row stands on whole pixels; the
// zipper is centred, and on most screens shorter than the diameter.
class Layout {

    var size as Number;
    var vertical as Boolean;
    // A square's side, and how far a lane moves out when fully open and half open.
    var square as Number;
    var open as Number;
    var half as Number;
    // Where the first square starts along the axis.
    var origin as Number;
    // A number's box: its height, the font's size; from the centre line to its near edge, the
    // same whatever the zipper does; and where it starts along the axis at 0 and at the most.
    var font as Number;
    var offset as Number;
    private var _from as Number;
    private var _to as Number;
    // Horizontal only: the box's width, in which the number is centred.
    private var _width as Number;
    private var _centre as Number;
    private var _inverted as Boolean;

    function initialize(size_ as Number, settings as Settings) {
        size = size_;
        vertical = settings.orientation == Settings.VERTICAL;
        _inverted = settings.axisDirection == Settings.AXIS_INVERTED;
        _centre = size_ / 2;
        square = size_ / 120 * 2;
        open = settings.unzipGap * square / 2;
        half = open / 2;
        origin = (size_ - Zipper.SQUARES * square) / 2;
        font = share(40);
        offset = square + open + share(settings.numberGap);
        _width = share(56);
        _from = share(vertical ? 24 : 16);
        _to = size_ - _from - (vertical ? font : _width);
    }

    // The spec's pixels are the mockup's, at 360.
    private function share(pixels as Number) as Number {
        return Math.round(pixels * size / 360.0).toNumber();
    }

    // Square i's corner, [x, y]. Even squares stand left of the centre line or above it, odd
    // ones across from them; swapped, the other way round (always-on, section 6.1).
    function corner(i as Number, shift as Number, swapped as Boolean) as [Number, Number] {
        var out = (shift == Zipper.OPEN) ? open : ((shift == Zipper.HALF) ? half : 0);
        var across = ((i % 2 == 0) != swapped) ? _centre - square - out : _centre + out;
        var along = origin + (_inverted ? Zipper.SQUARES - 1 - i : i) * square;
        return vertical ? [across, along] : [along, across];
    }

    // Where the box of a value from 0 to most starts along the axis.
    function along(value as Number, most as Number) as Number {
        var moved = value.toFloat() / most * (_to - _from);
        return Math.round(_inverted ? _to - moved : _from + moved).toNumber();
    }

    // A number's right edge and its box's top, [x, y], for text drawn right-justified; cell is
    // the width of two digits. All digits being as wide, a one-digit hour keeps the units'
    // place without a padding character.
    function hour(value as Number, cell as Number) as [Number, Number] {
        var at = along(value, 23);
        return vertical ? [_centre - offset, at] : [centred(at, cell), _centre - offset - font];
    }

    function minute(value as Number, cell as Number) as [Number, Number] {
        var at = along(value, 59);
        return vertical ? [_centre + offset + cell, at] : [centred(at, cell), _centre + offset];
    }

    private function centred(at as Number, cell as Number) as Number {
        return at + (_width + cell) / 2;
    }

    // Space Mono's baseline, from the top of a box as high as the font's size, where a browser
    // puts it: the middle of the box, plus half the ascent (1.12) less the descent (0.361).
    function baseline(top as Number) as Number {
        return top + Math.round(font * 0.8795).toNumber();
    }

}
