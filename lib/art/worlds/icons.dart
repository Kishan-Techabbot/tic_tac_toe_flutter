// Artwork constants drawn by tool/generate_art.mjs. Do not edit by hand.
import '../vector.dart';

enum Glyph {
  play,
  gamepad,
  palette,
  trophy,
  bars,
  gear,
  back,
  pause,
  restart,
  home,
  sound,
  mute,
  vibrate,
  lock,
  check,
  close,
  star,
  flame,
  gift,
  users,
  bot,
  leaf,
  shield,
  crown,
  pencil,
  info,
  trash,
  target,
}

const glyphArt = <Glyph, Art>{
  Glyph.play: Art(24, 24, [
    Shape(
      'M7 4.6v14.8a1.4 1.4 0 0 0 2.1 1.2l12-7.4a1.4 1.4 0 0 0 0-2.4l-12-7.4A1.4 1.4 0 0 0 7 4.6z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.gamepad: Art(24, 24, [
    Shape(
      'M7.2 6.5h9.6a5 5 0 0 1 4.9 4.2l.9 5a2.8 2.8 0 0 1-4.9 2.2L15.8 16H8.2l-1.9 1.9a2.8 2.8 0 0 1-4.9-2.2l.9-5a5 5 0 0 1 4.9-4.2z',
      part: Part.iconBody,
    ),
    Shape('M8 9.2v4M6 11.2h4M15.2 12.6h.02M17.8 10h.02', part: Part.iconCut),
  ]),
  Glyph.palette: Art(24, 24, [
    Shape(
      'M12 2.8a9.2 9.2 0 1 0 0 18.4c1.7 0 2.4-1.1 2.1-2.3-.3-1.5.5-2.7 2.1-2.7H18a3.2 3.2 0 0 0 3.2-3.5C20.7 6.9 16.9 2.8 12 2.8z',
      part: Part.iconBody,
    ),
    Shape('M7.2 12.5h.02M8.8 8h.02M13 6.6h.02M17 9.2h.02', part: Part.iconCut),
  ]),
  Glyph.trophy: Art(24, 24, [
    Shape(
      'M7.5 5.5H4c0 3.5 1.3 5.5 4 6M16.5 5.5H20c0 3.5-1.3 5.5-4 6',
      part: Part.iconLine,
    ),
    Shape(
      'M7 3.2h10v6.8a5 5 0 0 1-3.4 4.7l.5 3H16a1 1 0 0 1 1 1v2H7v-2a1 1 0 0 1 1-1h1.9l.5-3A5 5 0 0 1 7 10z',
      part: Part.iconBody,
    ),
    Shape('M10 6v3.5', part: Part.iconCut),
  ]),
  Glyph.bars: Art(24, 24, [
    Shape(
      'M4 13h3.6a.8.8 0 0 1 .8.8V20a.8.8 0 0 1-.8.8H4a.8.8 0 0 1-.8-.8v-6.2A.8.8 0 0 1 4 13zM10.2 8h3.6a.8.8 0 0 1 .8.8V20a.8.8 0 0 1-.8.8h-3.6a.8.8 0 0 1-.8-.8V8.8a.8.8 0 0 1 .8-.8zM16.4 3.2H20a.8.8 0 0 1 .8.8v16a.8.8 0 0 1-.8.8h-3.6a.8.8 0 0 1-.8-.8V4a.8.8 0 0 1 .8-.8z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.gear: Art(24, 24, [
    Shape(
      'M10.57 4.94L10.63 2.3L13.37 2.3L13.43 4.94L15.98 6.00L17.89 4.17L19.83 6.11L18.00 8.02L19.06 10.57L21.7 10.63L21.7 13.37L19.06 13.43L18.00 15.98L19.83 17.89L17.89 19.83L15.98 18.00L13.43 19.06L13.37 21.7L10.63 21.7L10.57 19.06L8.02 18.00L6.11 19.83L4.17 17.89L6.00 15.98L4.94 13.43L2.3 13.37L2.3 10.63L4.94 10.57L6.00 8.02L4.17 6.11L6.11 4.17L8.02 6.00Z',
      part: Part.iconBody,
    ),
    Shape(
      'M15.1 12A3.1 3.1 0 1 1 8.9 12A3.1 3.1 0 1 1 15.1 12Z',
      part: Part.iconHole,
    ),
  ]),
  Glyph.back: Art(24, 24, [
    Shape(
      'M13.6 3.8 5.9 11a1.4 1.4 0 0 0 0 2l7.7 7.2 2.9-3-5.5-5.2 5.5-5.2z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.pause: Art(24, 24, [
    Shape(
      'M6.5 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM14.5 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.restart: Art(24, 24, [
    Shape('M18.8 13.5A7 7 0 1 1 17 7', part: Part.iconLine),
    Shape('M20.6 3.2v7h-7z', part: Part.iconBody),
  ]),
  Glyph.home: Art(24, 24, [
    Shape(
      'M12 2.8 2.6 11l1.7 2 .9-.7v7.3a1.2 1.2 0 0 0 1.2 1.2h3.4v-5.6h4.4v5.6h3.4a1.2 1.2 0 0 0 1.2-1.2v-7.3l.9.7 1.7-2z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.sound: Art(24, 24, [
    Shape('M3.5 9h3.8L13 4.3v15.4L7.3 15H3.5z', part: Part.iconBody),
    Shape(
      'M16 9a4.2 4.2 0 0 1 0 6M18.6 6.2a8.2 8.2 0 0 1 0 11.6',
      part: Part.iconLine,
    ),
  ]),
  Glyph.mute: Art(24, 24, [
    Shape('M3.5 9h3.8L13 4.3v15.4L7.3 15H3.5z', part: Part.iconBody),
    Shape('M16.2 9.5l5 5M21.2 9.5l-5 5', part: Part.iconLine),
  ]),
  Glyph.vibrate: Art(24, 24, [
    Shape(
      'M9 3h6a1.5 1.5 0 0 1 1.5 1.5v15A1.5 1.5 0 0 1 15 21H9a1.5 1.5 0 0 1-1.5-1.5v-15A1.5 1.5 0 0 1 9 3z',
      part: Part.iconBody,
    ),
    Shape('M11 18h2', part: Part.iconCut),
    Shape('M4.6 8v8M1.9 10v4M19.4 8v8M22.1 10v4', part: Part.iconLine),
  ]),
  Glyph.lock: Art(24, 24, [
    Shape('M8 11V8a4 4 0 0 1 8 0v3', part: Part.iconLine),
    Shape(
      'M6 10.5h12a1.5 1.5 0 0 1 1.5 1.5v7.5A1.5 1.5 0 0 1 18 21H6a1.5 1.5 0 0 1-1.5-1.5V12A1.5 1.5 0 0 1 6 10.5z',
      part: Part.iconBody,
    ),
    Shape('M12 14.5v2.6', part: Part.iconCut),
  ]),
  Glyph.check: Art(24, 24, [
    Shape('M4.8 12.8l4.7 4.7L19.3 7', part: Part.iconLine),
  ]),
  Glyph.close: Art(24, 24, [
    Shape('M6 6l12 12M18 6L6 18', part: Part.iconLine),
  ]),
  Glyph.star: Art(24, 24, [
    Shape(
      'M12.00 2.6L14.76 8.8L21.51 9.51L16.47 14.05L17.88 20.69L12.00 17.3L6.12 20.69L7.53 14.05L2.49 9.51L9.24 8.8Z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.flame: Art(24, 24, [
    Shape(
      'M12.3 2.3c.8 3.7 6.2 5.7 6.2 11.7a6.5 6.5 0 0 1-13 0c0-2.7 1.4-4.3 2.5-5.3.2 1.8 1 2.7 1.9 3C9.5 8 10.8 4.7 12.3 2.3z',
      part: Part.iconBody,
    ),
    Shape(
      'M12 19c-1.6 0-2.6-1.1-2.6-2.5 0-1.5 1.3-2.3 2.6-3.7',
      part: Part.iconCut,
    ),
  ]),
  Glyph.gift: Art(24, 24, [
    Shape(
      'M3.5 8h17v4h-17zM5 12h14v8.2a.8.8 0 0 1-.8.8H5.8a.8.8 0 0 1-.8-.8z',
      part: Part.iconBody,
    ),
    Shape('M12 8v13', part: Part.iconCut),
    Shape(
      'M12 8C8 8 6.5 6.5 7 4.8S10.5 3 12 8c1.5-5 4.5-4.9 5-3.2S16 8 12 8z',
      part: Part.iconLine,
    ),
  ]),
  Glyph.users: Art(24, 24, [
    Shape(
      'M8.5 4.5a3.5 3.5 0 1 1 0 7 3.5 3.5 0 0 1 0-7zM2 19.5c0-4 2.7-6.3 6.5-6.3s6.5 2.3 6.5 6.3zM16.5 6a3 3 0 1 1-1 5.8 5.4 5.4 0 0 0 0-5.6 3 3 0 0 1 1-.2zM17 13.3c3 .2 5 2.3 5 5.7h-5a8 8 0 0 0-2.2-5.3 7 7 0 0 1 2.2-.4z',
      part: Part.iconBody,
    ),
  ]),
  Glyph.bot: Art(24, 24, [
    Shape('M12 7V3.5M3 12v4M21 12v4', part: Part.iconLine),
    Shape(
      'M7 7h10a2.5 2.5 0 0 1 2.5 2.5v7.5a2.5 2.5 0 0 1-2.5 2.5H7A2.5 2.5 0 0 1 4.5 17V9.5A2.5 2.5 0 0 1 7 7z',
      part: Part.iconBody,
    ),
    Shape('M9 12h.02M15 12h.02M9.5 16h5', part: Part.iconCut),
  ]),
  Glyph.leaf: Art(24, 24, [
    Shape(
      'M20.5 3.5C9.5 3 3.5 8.5 3.8 15.5c.1 3 2.2 5 5 5C16.5 20.5 21 13 20.5 3.5z',
      part: Part.iconBody,
    ),
    Shape('M6 19C8.5 14 12 10.5 16 8.2', part: Part.iconCut),
  ]),
  Glyph.shield: Art(24, 24, [
    Shape(
      'M12 2.5l8 2.8v6c0 5-3.3 8.5-8 10.3-4.7-1.8-8-5.3-8-10.3v-6z',
      part: Part.iconBody,
    ),
    Shape('M8.3 11.8l2.7 2.7L16 9', part: Part.iconCut),
  ]),
  Glyph.crown: Art(24, 24, [
    Shape(
      'M3 7.5l4.6 3.6L12 4l4.4 7.1L21 7.5 19.2 19H4.8z',
      part: Part.iconBody,
    ),
    Shape('M7.5 15.8h9', part: Part.iconCut),
  ]),
  Glyph.pencil: Art(24, 24, [
    Shape(
      'M15.6 3.6a1.6 1.6 0 0 1 2.3 0l2.5 2.5a1.6 1.6 0 0 1 0 2.3L8.8 20 3 21l1-5.8z',
      part: Part.iconBody,
    ),
    Shape('M13.5 6l4.5 4.5', part: Part.iconCut),
  ]),
  Glyph.info: Art(24, 24, [
    Shape(
      'M12 2.8a9.2 9.2 0 1 1 0 18.4 9.2 9.2 0 0 1 0-18.4z',
      part: Part.iconBody,
    ),
    Shape('M12 11v5.5M12 7.5h.02', part: Part.iconCut),
  ]),
  Glyph.trash: Art(24, 24, [
    Shape(
      'M5.5 8h13l-1 12a1.2 1.2 0 0 1-1.2 1.1H7.7A1.2 1.2 0 0 1 6.5 20zM4 4.8h5L10 3h4l1 1.8h5v2.2H4z',
      part: Part.iconBody,
    ),
    Shape('M10 11.5v6M14 11.5v6', part: Part.iconCut),
  ]),
  Glyph.target: Art(24, 24, [
    Shape(
      'M12 2.8a9.2 9.2 0 1 1 0 18.4 9.2 9.2 0 0 1 0-18.4z',
      part: Part.iconBody,
    ),
    Shape(
      'M12 7.5a4.5 4.5 0 1 1 0 9 4.5 4.5 0 0 1 0-9zM12 12h.02',
      part: Part.iconCut,
    ),
  ]),
};
