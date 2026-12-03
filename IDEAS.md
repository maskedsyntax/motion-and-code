# Motion & Code — 200 Animation Ideas

An idea backlog for future Motion & Code demos. Check an item when a working demo exists in this repository.

- `[x]` Built
- `[ ]` Upcoming
- `⭐` Recommended for reach-first reels

Current catalog progress: **31 / 200 concepts built**, represented by **38 demos across the Flutter and Swift gallery apps**. Some demos cover more than one closely related concept.

## Latest Completed Batch

Confirmed against the gallery catalogs on 2026-09-28. All matching backlog entries below are marked built.

- [x] **#1 — Liquid Submit Button** (Flutter)
- [x] **#2 — Send Button Rocket** (Flutter)
- [x] **#4 — Like Explosion** (Flutter)
- [x] **#5 — Magnetic Button** (Flutter)
- [x] **#6 — Hold-to-Confirm Button** (Flutter)

## Completed Five Animation Batch — 2026-09-28

Selected from the unchecked backlog and delivered by five dedicated subagents. All five now have gallery entries, portrait previews, autoplay, interaction support, and Reduced Motion alternatives.

### 1. #8 — Add-to-Cart Button (Flutter)

- **Hook:** A product springs into a cart, the badge ticks up, and the cart rolls out of the button.
- **Motion:** Press squash → product arc → cart impact and bounce → badge number roll → cart departure → reset.
- **Interaction:** Tap to add; autoplay repeats a single purchase gesture.

### 2. #101 — Vinyl Record Player (SwiftUI)

- **Hook:** A record slides out of its sleeve, lands on the platter, and starts spinning as the tonearm lowers.
- **Motion:** Sleeve reveal → record settle → tonearm swing → groove highlights and rotation → tonearm lift → return.
- **Interaction:** Tap to play or pause; use simulated playback without audio permissions.

### 3. #90 — Portal Navigation (Flutter)

- **Hook:** A small destination thumbnail opens into a glowing portal that swallows the screen.
- **Motion:** Press compression → expanding circular mask → destination parallax → full-screen settle → portal contraction.
- **Interaction:** Tap to enter and return; autoplay completes both transitions.

### 4. #140 — Rain-to-Flower (SwiftUI)

- **Hook:** Rain hits a tiny patch of soil, a shoot emerges, and a flower unfolds into a full-screen bloom.
- **Motion:** Droplet impacts → stem growth → leaf unfurl → staggered petal bloom → petals drift away → reset.
- **Interaction:** Tap to replay the growth sequence; keep rain and petal paths deterministic.

### 5. #192 — AirDrop-Style Transfer (Flutter)

- **Hook:** A photo dissolves into travelling particles between two devices and reassembles on the receiving screen.
- **Motion:** Device proximity pulse → photo lift → particle stream → receiver reconstruction → success ripple → return.
- **Interaction:** Tap to transfer; simulate the entire exchange offline.

All five studies use an 8-second loop and include a gallery entry, portrait preview, focused tests, and Reduced Motion alternatives. Vinyl uses play/pause; the other studies support replay.

## Delivered 5 Project Map

Random draw from the unchecked backlog on 2026-08-25, now delivered as working gallery demos with previews and tests.

### 1. #41 — 3D Credit Card Flip (Flutter)

- **Hook:** A premium card floats above a dark wallet, catches the light, and flips to expose its signed back.
- **Motion:** Front settle → slight perspective tilt → 180° spring flip → magnetic-stripe/detail reveal → return loop. Drag controls tilt; tap triggers the flip.
- **Build:** Add `lib/demos/credit_card_flip.dart`, render both faces with a perspective `Matrix4`, hide the mirrored face past 90°, and reuse the wallet study's visual language without coupling the demos.
- **Ship:** Add the newest catalog entry and preview image; test that a tap reaches the back face and a second tap returns to the front.
- **Done when:** The card never mirrors or clips at 90°, works at gallery phone sizes, supports repeat taps safely, and completes a clean 6–8 second autoplay loop.

### 2. #156 — Step Counter (SwiftUI)

- **Hook:** One oversized shoe print walks across the display while the count races toward a daily goal.
- **Motion:** Footfall → number roll → progress-ring fill → milestone color shift → 10,000-step celebration → reset. Use generated demo data; no HealthKit dependency.
- **Build:** Add `Sources/Demos/StepCounterDemo.swift` with a `TimelineView`, a trim-based goal ring, alternating footprint transforms, and an animatable rolling number.
- **Ship:** Register the demo in `DemoCatalog`, add its preview asset, and test catalog ordering plus deterministic milestone/state calculations.
- **Done when:** Count, ring, and footprints remain synchronized, Reduced Motion swaps walking/parallax for fades, and the loop reads clearly without live fitness permissions.

### 3. #82 — Floating Bubble Navigation (Flutter)

- **Hook:** A luminous selection bubble lifts out of the tab bar, arcs to the tapped destination, then settles into its new icon.
- **Motion:** Tap → bubble squash → curved travel → destination overshoot → page-content crossfade. Rapid taps retarget from the bubble's current position.
- **Build:** Add `lib/demos/floating_bubble_navigation.dart`; drive one normalized controller through a custom quadratic path painter and interpolate the destination page's palette and content.
- **Ship:** Add the catalog entry and preview; test all tab destinations, rapid retargeting, and final selected semantics.
- **Done when:** The bubble follows a visible arc rather than a straight slide, never jumps on interrupted motion, exposes the selected tab accessibly, and autoplays through all tabs.

### 4. #17 — Elastic Toggle (Flutter)

- **Hook:** The thumb sticks to its starting edge, stretches like rubber, snaps across, and sends a soft ripple through the control.
- **Motion:** Press compression → drag stretch → release snap → damped wobble → color/icon resolution. Tap and drag must share the same state machine.
- **Build:** Add `lib/demos/elastic_toggle.dart` with a gesture-driven custom painter, spring simulation, threshold/velocity resolution, and semantic `toggled` state.
- **Ship:** Add the catalog entry and preview; test tap, committed drag, cancelled drag, and mid-animation reversal.
- **Done when:** The toggle tracks the finger without lag, resolves predictably from either direction, remains usable with Reduced Motion, and loops without accumulating controller drift.

### 5. #194 — Shazam-Style Listening Screen (SwiftUI)

- **Hook:** A quiet central listening orb blooms into concentric audio waves, identifies a track, and transforms into compact result artwork.
- **Motion:** Idle breath → listening pulse field → frequency surge → match flash → result-card reveal → hold → dissolve and restart.
- **Build:** Add `Sources/Demos/ListeningPulseDemo.swift`; use `Canvas`/`TimelineView` for deterministic rings and particles, a small phase enum for orchestration, and simulated audio levels so the demo stays offline.
- **Ship:** Register it in `DemoCatalog`, add its preview asset, and unit-test phase transitions and catalog ordering.
- **Done when:** The pulse field holds 60 fps on a current phone, the match payoff is legible with sound off, Reduced Motion simplifies the waves, and no microphone or music-recognition permission is required.

### Slate-wide delivery rules

- Ship in the draw order above; each project is independently releasable.
- Keep each animation as one gallery demo with autoplay, tap-to-replay, and a deterministic non-networked data path.
- Every project includes its source file, newest-first catalog registration, portrait preview, focused interaction/state test, and README catalog update.
- Mark the matching backlog item complete only after the gallery route opens successfully and the framework test suite passes.

## 1. Buttons & Micro-interactions

- [x] **1. Liquid Submit Button** ⭐ — Button compresses, fills like liquid, turns into a checkmark, then resets. Built as [Liquid Submit](flutter/motionandcode_flutter/lib/demos/liquid_submit_button.dart).
- [x] **2. Send Button Rocket** — Tap Send and the icon transforms into a tiny rocket that launches away. Built as [Send Rocket](flutter/motionandcode_flutter/lib/demos/send_button_rocket.dart).
- [x] **3. Download Button** — Arrow/progress animation resolves into an installed state. Built as [App Store Download Button](flutter/motionandcode_flutter/lib/demos/app_store_download.dart).
- [x] **4. Like Explosion** — Heart expands with tiny hearts and particles exploding outward. Built as [Like Explosion](flutter/motionandcode_flutter/lib/demos/like_explosion.dart).
- [x] **5. Magnetic Button** — Button subtly follows the cursor or finger before snapping back. Built as [Magnetic Button](flutter/motionandcode_flutter/lib/demos/magnetic_button.dart).
- [x] **6. Hold-to-Confirm Button** — Holding gradually fills the button until it transforms into a checkmark. Built as [Hold to Confirm](flutter/motionandcode_flutter/lib/demos/hold_to_confirm_button.dart).
- [x] **7. Delete Button** — Trash icon opens, item falls inside, and the lid closes. Built as [Delete Button](flutter/motionandcode_flutter/lib/demos/delete_button.dart).
- [x] **8. Add-to-Cart Button** ⭐ — Product icon jumps into a cart and the cart rolls away. Built as [Add-to-Cart Button](flutter/motionandcode_flutter/lib/demos/add_to_cart_button.dart).
- [x] **9. Morphing Play Button** — Play morphs into pause, stop, rewind, and back to play. Built as [Morphing Play](flutter/motionandcode_flutter/lib/demos/morphing_play_button.dart).
- [x] **10. Jelly Button** — Button squishes and wobbles like jelly when tapped. Built as [Jelly Button](flutter/motionandcode_flutter/lib/demos/jelly_button.dart).
- [ ] **11. Neon Power Button** — Power symbol activates and illuminates the surrounding UI.
- [ ] **12. Ripple Button** — Multiple concentric ripples propagate from the touch location.
- [ ] **13. Sliding Confirm Button** — Drag a handle across to confirm, followed by a success animation.
- [ ] **14. 3D Press Button** — Chunky button physically depresses and rebounds.
- [ ] **15. Paper Fold Button** — Button folds inward before revealing another action.
- [ ] **16. Glitch Button** — Button glitches briefly before changing state.
- [x] **17. Elastic Toggle** — Toggle knob stretches like rubber while switching sides. Built as [Elastic Toggle](flutter/motionandcode_flutter/lib/demos/elastic_toggle.dart).
- [x] **18. Day/Night Toggle** ⭐ — Sun travels across the toggle and transforms into a moon. Built as [Theme Switcher](flutter/motionandcode_flutter/lib/demos/theme_switcher.dart).
- [ ] **19. Lock Toggle** — Padlock closes while the surrounding interface dims.
- [ ] **20. Voice Button** — Microphone expands into an animated audio waveform.

## 2. Loading Animations

- [ ] **21. Orbit Loader** — Small planets orbit a glowing central sphere.
- [ ] **22. DNA Loader** — Two strands twist into a looping DNA helix.
- [x] **23. Liquid Blob Loader** ⭐ — Several blobs merge and separate continuously.
- [ ] **24. Pac-Man Loader** — Pac-Man travels across dots and loops back.
- [ ] **25. Infinity Loader** — Light travels endlessly around an infinity symbol.
- [ ] **26. Cube Loader** — Isometric cubes rotate and rearrange themselves.
- [ ] **27. Bouncing Ball Loader** — Ball bounces across letters spelling LOADING.
- [ ] **28. Coffee Loader** — Cup gradually fills while steam rises.
- [ ] **29. Battery Loader** — Battery charges from empty to full and resets.
- [ ] **30. Cloud Loader** — Cloud rains into a pool that rises into another cloud.
- [ ] **31. Portal Loader** ⭐ — Particles spiral into a glowing portal.
- [ ] **32. Solar-System Loader** — Multiple planets orbit at different speeds.
- [ ] **33. Hourglass Loader** — Sand falls, the hourglass rotates, and the cycle repeats.
- [ ] **34. Wave Loader** — Vertical bars create a travelling sine wave.
- [ ] **35. Fingerprint Loader** — Fingerprint lines illuminate sequentially.
- [ ] **36. Maze Loader** — Dot travels through a miniature animated maze.
- [ ] **37. Snake Loader** — Segmented snake chases its tail around a circular path.
- [ ] **38. Pulse Loader** — ECG pulse travels across the screen.
- [ ] **39. Fire Loader** — Stylized flames grow as progress increases.
- [ ] **40. Pixel Loader** — Pixels assemble into an icon and scatter again.

## 3. Cards

- [x] **41. 3D Credit Card Flip** — Credit card rotates to reveal its back. Built as [Credit Card Flip](flutter/motionandcode_flutter/lib/demos/credit_card_flip.dart).
- [ ] **42. Glassmorphism Card Reveal** — Frosted card emerges from blur.
- [x] **43. Stacked Cards** ⭐ — Cards fan, expand, and focus with depth. Built as [Wallet Card Stack](flutter/motionandcode_flutter/lib/demos/wallet_card_stack.dart).
- [ ] **44. Tinder Swipe Card** — Profile card tilts, flies away, and reveals another.
- [x] **45. Expandable Music Card** ⭐ — Mini player expands into a full player. Built as [Apple Music Album Expansion](swiftui/motionandcode_swift/Sources/Demos/AppleMusicExpansionDemo.swift).
- [ ] **46. Weather Card Transformation** — Sunny weather gradually becomes rainy.
- [x] **47. Holographic Card** ⭐ — Gradient reflection moves across a tilted card. Built as [Holographic 3D Card](flutter/motionandcode_flutter/lib/demos/holographic_card.dart).
- [ ] **48. Profile Card Expansion** — Avatar expands into a full profile page.
- [ ] **49. Floating Product Card** — Product levitates while the card rotates slightly.
- [x] **50. Card-to-Page Transition** ⭐ — Small card expands seamlessly into a complete page. Built into [Apple Music Album Expansion](swiftui/motionandcode_swift/Sources/Demos/AppleMusicExpansionDemo.swift).

## 4. Text Animations

- [ ] **51. Liquid Text Reveal** — Text appears through a moving liquid mask.
- [ ] **52. Typewriter Animation** — Phrase types itself, deletes, and types another.
- [ ] **53. Glitch Text** — Text splits into displaced channels before stabilizing.
- [x] **54. Scramble Text** ⭐ — Random characters rapidly resolve into a word.
- [ ] **55. Wave Text** — Letters move through a smooth sine wave.
- [ ] **56. Falling Letters** — Letters fall from above and bounce into position.
- [ ] **57. Elastic Typography** ⭐ — Word stretches horizontally and snaps back.
- [ ] **58. Circular Text** — Phrase rotates continuously around an icon.
- [ ] **59. Neon Text** — Letters flicker before fully illuminating.
- [ ] **60. Text Explosion** — Word breaks into individual characters and reforms.
- [ ] **61. Gradient Sweep Text** — Moving gradient travels across large typography.
- [ ] **62. 3D Rotating Word** — Word rotates around its vertical axis.
- [ ] **63. Text Tunnel** — Repeated text travels toward the camera.
- [ ] **64. Masked Image Text** — Moving image or gradient is visible only inside letters.
- [ ] **65. Text Reflection** — Animated reflection sweeps underneath typography.
- [ ] **66. Split Text Reveal** — Top and bottom halves slide together.
- [ ] **67. Letter Dominoes** — Characters fall sequentially like dominoes.
- [ ] **68. Smoke Text Reveal** — Characters emerge from simulated smoke.
- [ ] **69. Counter Animation** — Number smoothly counts from 0 to 10,000.
- [ ] **70. Slot-Machine Text** ⭐ — Characters spin vertically before locking into a word.

## 5. Icons

- [ ] **71. Hamburger-to-X** — Menu icon smoothly morphs into a close icon.
- [ ] **72. Bell Ring** — Notification bell swings with tiny vibration lines.
- [ ] **73. Heart Morph** — Outline heart fills and pulses.
- [ ] **74. Bookmark Fold** — Bookmark folds downward like paper.
- [ ] **75. Wi-Fi Search** — Wi-Fi arcs propagate outward sequentially.
- [ ] **76. Location Pin Drop** — Pin falls, bounces, and sends out a map ripple.
- [ ] **77. Animated Settings Gear** — Multiple gears rotate together.
- [ ] **78. Sun-to-Moon Icon** — Rays retract while the sun becomes a crescent.
- [ ] **79. Eye Password Animation** — Eye opens and closes when password visibility changes.
- [ ] **80. Speaker Animation** — Sound waves expand according to volume.

## 6. Navigation

- [x] **81. Liquid Bottom Navigation** ⭐ — Selected tab creates a fluid indentation and springing icon. Built as [Fluid Navigation Bar](flutter/motionandcode_flutter/lib/demos/fluid_nav_bar.dart).
- [x] **82. Floating Bubble Navigation** — Selection bubble travels between tabs. Built as [Floating Bubble Navigation](flutter/motionandcode_flutter/lib/demos/floating_bubble_navigation.dart).
- [x] **83. Expanding FAB Menu** — Floating action button bursts into multiple actions. Built as [Gooey FAB Menu](flutter/motionandcode_flutter/lib/demos/gooey_fab_menu.dart).
- [ ] **84. Circular Navigation Menu** — Menu items orbit outward around the main button.
- [ ] **85. Morphing Sidebar** — Thin icon rail expands into a full sidebar.
- [ ] **86. Animated Tab Indicator** — Indicator stretches and slides between tabs.
- [ ] **87. Gooey Navigation** ⭐ — Tabs merge through metaball-style blobs.
- [ ] **88. 3D Page Navigation** — Current page rotates away like a cube.
- [ ] **89. Paper Page Transition** — Screen folds over like turning paper.
- [x] **90. Portal Navigation** — Tap an element and the next screen emerges through it. Built as [Portal Navigation](flutter/motionandcode_flutter/lib/demos/portal_navigation.dart).

## 7. Login & Forms

- [ ] **91. Animated Login Form** — Username and password fields assemble sequentially.
- [ ] **92. Success Checkmark** — Circle draws itself followed by a checkmark.
- [ ] **93. Error Shake** — Input field shakes while error text unfolds underneath.
- [ ] **94. Floating Label Field** — Placeholder smoothly becomes a floating label.
- [ ] **95. Password Strength Meter** — Bar evolves from weak to strong with animated states.
- [ ] **96. OTP Boxes** — Digits bounce into individual OTP fields.
- [ ] **97. Face-ID Scanner** — Animated scanning beam passes across a face outline.
- [ ] **98. Fingerprint Login** — Fingerprint illuminates outward from the touch point.
- [ ] **99. Login-to-Home Transition** — Login card shrinks and becomes part of the home screen.
- [ ] **100. Animated Signup Progress** — Steps connect progressively as the form advances.

## 8. Music & Audio

- [x] **101. Vinyl Record Player** ⭐ — Record spins while the tonearm moves into position. Built as [Vinyl Record Player](swiftui/motionandcode_swift/Sources/Demos/VinylRecordPlayerDemo.swift).
- [ ] **102. Spotify-Style Player** — Album artwork expands while controls appear.
- [ ] **103. Audio Equalizer** — Dozens of bars react to simulated music.
- [ ] **104. Circular Audio Visualizer** ⭐ — Frequency bars pulse around album artwork.
- [ ] **105. Waveform Scrubber** — Playhead travels across an animated waveform.
- [ ] **106. Cassette Tape** — Cassette reels rotate continuously.
- [ ] **107. Boombox Animation** — Speaker cones pulse with the beat.
- [ ] **108. Headphone Animation** — Headphones unfold and surround an album cover.
- [ ] **109. Music Notes Explosion** — Notes emerge from a speaker and float upward.
- [ ] **110. Album Stack** — Album covers continuously shuffle through a stack.

## 9. Weather

- [ ] **111. Animated Rain Window** — Droplets slide down a glass-like screen.
- [x] **112. Thunderstorm Card** — Clouds move, lightning flashes, and rain falls. Built as [Dynamic Weather Animation](swiftui/motionandcode_swift/Sources/Demos/DynamicWeatherDemo.swift).
- [ ] **113. Snow Globe Weather** — Snow particles swirl around a miniature landscape.
- [ ] **114. Sunrise Animation** — Sun rises behind mountains while the sky changes.
- [ ] **115. Sunset Animation** — Reverse transition into stars and moonlight.
- [ ] **116. Wind Animation** — Leaves travel across the screen following curved paths.
- [ ] **117. Cloud Morph** — Clouds continuously merge and separate.
- [ ] **118. Temperature Gauge** — Mercury rises while colors and weather icon change.
- [ ] **119. Weather Carousel** — Swipe through animated sunny, cloudy, rainy, and snowy states.
- [ ] **120. Lightning Loader** — Electric arcs repeatedly illuminate a cloud.

## 10. Space

- [ ] **121. Black Hole** ⭐ — Stars spiral toward a central black hole.
- [ ] **122. Rocket Launch** — Rocket shakes, ignites, and launches off-screen.
- [ ] **123. Planet Orbit** — Several planets orbit a stylized sun.
- [ ] **124. Moon Phases** — Moon cycles through its phases.
- [ ] **125. Meteor Shower** — Meteors streak diagonally across a star field.
- [ ] **126. Warp Speed** — Stars stretch toward the viewer.
- [ ] **127. Astronaut Float** — Tiny astronaut slowly floats across the screen.
- [ ] **128. Galaxy Spiral** — Thousands of particles rotate into a galaxy.
- [ ] **129. Satellite Orbit** — Satellite circles Earth while emitting signals.
- [ ] **130. Alien Radar** — Radar sweeps until an unidentified object appears.

## 11. Nature

- [ ] **131. Growing Plant** — Seed sprouts into a full plant.
- [ ] **132. Blooming Flower** — Petals unfold sequentially.
- [ ] **133. Falling Leaves** — Leaves rotate naturally while falling.
- [ ] **134. Water Ripple** — Touch creates realistic expanding circular waves.
- [ ] **135. Ocean Waves** — Layered waves continuously move across the screen.
- [ ] **136. Fish Swimming** — Small school of fish moves around obstacles.
- [ ] **137. Butterfly Flight** — Butterfly follows a curved path with flapping wings.
- [ ] **138. Fireflies** — Glowing particles drift through a dark forest scene.
- [ ] **139. Mountain Parallax** — Multiple mountain layers move at different speeds.
- [x] **140. Rain-to-Flower** — Rain falls and causes flowers to bloom. Built as [Rain-to-Flower](swiftui/motionandcode_swift/Sources/Demos/RainToFlowerDemo.swift).

## 12. Physics & Satisfying Motion

- [ ] **141. Newton’s Cradle** — Balls swing with simulated momentum.
- [ ] **142. Domino Chain** ⭐ — Dominoes fall one after another.
- [ ] **143. Bouncing Balls** — Multiple balls bounce with different elasticity.
- [ ] **144. Pendulum Grid** — Pendulums create mesmerizing wave patterns.
- [ ] **145. Marble Track** — Ball travels along a curved track.
- [ ] **146. Gravity Box** — Objects fall and collide inside a container.
- [ ] **147. Spring Chain** — Connected circles stretch and rebound.
- [ ] **148. Balloon Inflation** — Balloon grows, floats, and pops.
- [ ] **149. Stacking Blocks** — Blocks drop and create a tower.
- [ ] **150. Magnetic Particles** — Hundreds of particles attract toward a moving point.

## 13. Progress & Data

- [ ] **151. Circular Progress Ring** — Ring smoothly progresses from 0 to 100%.
- [ ] **152. Liquid Progress Bar** — Fluid flows across a container.
- [ ] **153. Animated Bar Chart** — Bars grow and rearrange by value.
- [ ] **154. Animated Line Chart** — Line draws itself while points pulse.
- [ ] **155. Radial Dashboard** — Multiple gauges animate simultaneously.
- [x] **156. Step Counter** — Footstep icon walks while the number increases. Built as [Step Counter](swiftui/motionandcode_swift/Sources/Demos/StepCounterDemo.swift).
- [ ] **157. Storage Visualization** — Segments dynamically fill a storage ring.
- [ ] **158. Battery Dashboard** — Energy flows into a battery visualization.
- [ ] **159. Goal Completion** — Progress reaches 100% and triggers confetti.
- [ ] **160. GitHub-Style Contribution Grid** — Squares illuminate in a travelling pattern.

## 14. Gaming

- [ ] **161. Pixel Character Run** — Tiny character endlessly runs through scenery.
- [ ] **162. Mario-Style Coin** — Coin rotates, jumps, and disappears.
- [ ] **163. Health Bar Damage** — Character takes damage and the health bar dramatically drops.
- [ ] **164. XP Level Up** — Experience bar fills followed by a LEVEL UP explosion.
- [ ] **165. Loot Box** — Chest shakes, opens, and emits glowing loot.
- [ ] **166. Sword Slash** — Sword cuts across the screen leaving a glowing trail.
- [ ] **167. Boss Health Bar** — Giant bar appears and progressively drains.
- [ ] **168. Game Achievement** — Achievement notification slides in with particles.
- [ ] **169. Pixel Portal** — Pixel character enters a portal and appears elsewhere.
- [ ] **170. Retro Game Over** — Pixel scene glitches into GAME OVER.

## 15. Creative UI

- [ ] **171. Liquid Calendar** — Selected date flows between calendar cells.
- [ ] **172. Animated Clock** — Clock hands accelerate through an entire day.
- [ ] **173. Alarm Clock Ring** — Alarm shakes aggressively before being dismissed.
- [ ] **174. Morphing Calculator** — Calculator buttons transform after calculation.
- [ ] **175. Animated QR Scanner** — Scanner line passes over a QR code.
- [ ] **176. Contactless Payment** — Card approaches a terminal and emits NFC waves.
- [ ] **177. Wallet Animation** — Card slides elegantly into a digital wallet.
- [ ] **178. Map Route Animation** — Route draws between two points while a vehicle travels along it.
- [ ] **179. Delivery Tracker** — Scooter moves between animated checkpoints.
- [ ] **180. Flight Tracker** — Plane follows a curved path between cities.

## 16. Experimental / “How Is This Flutter?”

- [ ] **181. Metaball Simulation** ⭐ — Gooey circles merge and split continuously.
- [ ] **182. Particle Vortex** — Thousands of particles spiral around the cursor.
- [ ] **183. Cloth-Like Grid** — Grid bends and ripples as though made from fabric.
- [ ] **184. Fluid Gradient Mesh** — Large colorful blobs continuously deform.
- [x] **185. 3D Card Tilt** — Card responds to pointer movement and springs back. Built into [Holographic 3D Card](flutter/motionandcode_flutter/lib/demos/holographic_card.dart).
- [ ] **186. Infinite Zoom** — Scene continuously zooms into itself.
- [ ] **187. Kaleidoscope** — Geometric shapes create a repeating symmetrical animation.
- [ ] **188. Hypnotic Spiral** — Lines rotate into an optical illusion.
- [ ] **189. Particle Logo Reveal** — Particles converge to create the Flutter logo and scatter again.
- [ ] **190. Glass Refraction** — Floating glass orb distorts objects underneath it.

## 17. High-Impact Reel Ideas

- [x] **191. iPhone Dynamic Island Animation** ⭐ — Island expands into a live activity and collapses. Built as [Dynamic Island Clone](flutter/motionandcode_flutter/lib/demos/dynamic_island.dart).
- [x] **192. AirDrop-Style Transfer** — Two devices exchange a file using travelling particles. Built as [AirDrop-Style Transfer](flutter/motionandcode_flutter/lib/demos/airdrop_transfer.dart).
- [ ] **193. Apple Pay-Style Success** — Payment card appears followed by a satisfying checkmark.
- [x] **194. Shazam-Style Listening Screen** — Concentric animated waves pulse while “listening.” Built as [Listening Pulse](swiftui/motionandcode_swift/Sources/Demos/ListeningPulseDemo.swift).
- [ ] **195. Uber-Style Car Tracking** — Tiny car smoothly navigates a curved map route.
- [ ] **196. Food Delivery Journey** — Order moves through cooking, pickup, and delivery states.
- [ ] **197. Chat Message Animation** — Messages arrive with a typing indicator, reactions, and read receipts.
- [ ] **198. Notification Storm** — Notifications rapidly stack before collapsing into one icon.
- [ ] **199. Phone Charging Animation** — Cable connects and energy particles flow into a battery.
- [ ] **200. Flutter Logo Grand Finale** — Shapes, particles, and gradients converge into the Flutter logo, which dissolves to restart the loop.

## Completed Motion & Code Originals

These finished demos do not directly duplicate a catalog item above:

- [x] [Infinite Carousel](flutter/motionandcode_flutter/lib/demos/infinite_carousel.dart) — Center-focused looping carousel with fluid depth motion.
- [x] [Folder Explosion](flutter/motionandcode_flutter/lib/demos/folder_explosion.dart) — Folder bursts into scattered file cards and collapses back.
- [x] [Glass Music Player](flutter/motionandcode_flutter/lib/demos/glass_music_player.dart) — Frosted mini player with ambient motion and playback progress.
- [x] [Elastic Swipe-to-Delete](flutter/motionandcode_flutter/lib/demos/elastic_swipe.dart) — Rubber-band swipe action with sparks and collapsing task cards.
- [x] [Calculator AI+](flutter/motionandcode_flutter/lib/demos/calculator_ai.dart) — Paywalled equals button, fake checkout, confetti, and a deliberately wrong answer.
- [x] [Runway Cut](flutter/motionandcode_flutter/lib/demos/runway_cut.dart) — Editorial outfit assembly ending in a camera-flash reveal.
- [x] [Year in Sound](flutter/motionandcode_flutter/lib/demos/year_in_sound.dart) — Year-end music recap told as six story cards with circular wipes, count-ups and a share card.
- [x] [Minimap GPS](flutter/motionandcode_flutter/lib/demos/minimap_gps.dart) — Open-world style rotating minimap that traces a GPS route and pays out on arrival.
- [x] [Neon Coast](flutter/motionandcode_flutter/lib/demos/neon_coast.dart) — Synthwave sunset loading screen with a sliced sun, flickering skyline, bridge light trails and swaying palms.

## Reel Format

Use an **8-second master loop** for most projects:

- **0.0–1.0s:** Establish the initial state.
- **1.0–3.0s:** Begin the main animation.
- **3.0–6.0s:** Land the most visually impressive movement.
- **6.0–7.5s:** Return or morph toward the initial state.
- **7.5–8.0s:** Restore the exact starting frame.

Record about **16 seconds** so viewers see the loop twice. Keep the frame minimal and let one animation dominate the screen.
