import {Circle, Line, Path, Polygon, makeScene2D} from '@motion-canvas/2d';
import {all, createRef, easeInCubic, easeOutCubic} from '@motion-canvas/core';

const STEEL = '#83c3c6';
const GOLD = '#d7b774';
const LIGHT = '#f2e5be';

const fragments = [
  {from: [-8, -7], to: [-178, -148], rotation: -138, color: GOLD},
  {from: [-3, -10], to: [-30, -192], rotation: -98, color: LIGHT},
  {from: [5, -8], to: [174, -92], rotation: -22, color: STEEL},
  {from: [-8, 7], to: [-186, 108], rotation: 150, color: STEEL},
  {from: [2, 9], to: [54, 190], rotation: 80, color: GOLD},
  {from: [9, 2], to: [190, 48], rotation: 14, color: LIGHT},
] as const;

export default makeScene2D(function* (view) {
  const shock = createRef<Circle>();
  const tealWake = createRef<Path>();
  const giltEdge = createRef<Path>();
  const hotEdge = createRef<Path>();
  const crossCut = createRef<Path>();
  const impact = createRef<Polygon>();
  const sparks = fragments.map(() => createRef<Line>());

  view.add(
    <>
      <Circle
        ref={shock}
        size={30}
        stroke={STEEL}
        lineWidth={8}
        opacity={0.44}
      />
      <Path
        ref={tealWake}
        data="M -220 120 C -180 -35 -82 -170 34 -170 C 112 -170 182 -129 218 -61"
        start={0}
        end={0.19}
        stroke={STEEL}
        lineWidth={54}
        lineCap="round"
        opacity={0.72}
      />
      <Path
        ref={giltEdge}
        data="M -220 120 C -180 -35 -82 -170 34 -170 C 112 -170 182 -129 218 -61"
        start={0}
        end={0.16}
        stroke={GOLD}
        lineWidth={30}
        lineCap="round"
        opacity={0.98}
      />
      <Path
        ref={hotEdge}
        data="M -220 120 C -180 -35 -82 -170 34 -170 C 112 -170 182 -129 218 -61"
        start={0}
        end={0.14}
        stroke={LIGHT}
        lineWidth={9}
        lineCap="round"
        opacity={0.98}
      />
      <Path
        ref={crossCut}
        data="M -132 207 C -82 130 19 5 158 -163"
        start={0}
        end={0.18}
        stroke={LIGHT}
        lineWidth={18}
        lineCap="round"
        opacity={0.86}
      />
      <Polygon
        ref={impact}
        sides={4}
        size={58}
        rotation={0}
        fill={LIGHT}
        opacity={0.94}
      />
      {sparks.map((spark, index) => (
        <Line
          ref={spark}
          points={[[-22, 0], [22, 0]]}
          position={fragments[index].from}
          rotation={fragments[index].rotation}
          stroke={fragments[index].color}
          lineWidth={8}
          lineCap="round"
          opacity={0.94}
        />
      ))}
    </>,
  );

  // Four authored samples at 12 fps. The atlas is downsampled for Godot, while
  // the 512 px render is retained for the HyperFrames promo composition.
  yield* all(
    shock().size(410, 0.25, easeOutCubic),
    shock().opacity(0, 0.25, easeInCubic),
    tealWake().end(1, 0.15, easeOutCubic),
    tealWake().start(0.48, 0.19, easeInCubic),
    tealWake().opacity(0.04, 0.25, easeInCubic),
    giltEdge().end(1, 0.16, easeOutCubic),
    giltEdge().start(0.43, 0.19, easeInCubic),
    giltEdge().opacity(0.12, 0.25, easeInCubic),
    hotEdge().end(1, 0.15, easeOutCubic),
    hotEdge().start(0.45, 0.18, easeInCubic),
    hotEdge().opacity(0.04, 0.23, easeInCubic),
    crossCut().end(1, 0.12, easeOutCubic),
    crossCut().opacity(0, 0.22, easeInCubic),
    impact().size(76, 0.065, easeOutCubic).to(16, 0.18, easeInCubic),
    impact().opacity(0, 0.23, easeInCubic),
    ...sparks.map((spark, index) =>
      all(
        spark().position(fragments[index].to, 0.25, easeOutCubic),
        spark().opacity(0.16, 0.25, easeInCubic),
      ),
    ),
  );
});
