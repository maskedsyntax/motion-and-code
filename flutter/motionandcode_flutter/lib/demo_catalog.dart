import 'demos/add_to_cart_button.dart' as cart;
import 'demos/delete_button.dart' as delete_button;
import 'demos/morphing_play_button.dart' as morph_play;
import 'demos/jelly_button.dart' as jelly;
import 'demos/liquid_blob_loader.dart' as blob_loader;
import 'demos/scramble_text.dart' as scramble;
import 'demos/year_in_sound.dart' as year_in_sound;
import 'demos/minimap_gps.dart' as minimap;
import 'demos/neon_coast.dart' as neon_coast;
import 'demos/portal_navigation.dart' as portal;
import 'demos/airdrop_transfer.dart' as transfer;
import 'package:flutter/material.dart';

import 'demos/app_store_download.dart' as app_store;
import 'demos/calculator_ai.dart' as calculator;
import 'demos/credit_card_flip.dart' as credit_card;
import 'demos/dynamic_island.dart' as dynamic_island;
import 'demos/elastic_swipe.dart' as elastic;
import 'demos/elastic_toggle.dart' as elastic_toggle;
import 'demos/floating_bubble_navigation.dart' as floating_bubble;
import 'demos/fluid_nav_bar.dart' as fluid;
import 'demos/folder_explosion.dart' as folder;
import 'demos/glass_music_player.dart' as glass;
import 'demos/gooey_fab_menu.dart' as gooey;
import 'demos/holographic_card.dart' as holographic;
import 'demos/hold_to_confirm_button.dart' as hold_confirm;
import 'demos/infinite_carousel.dart' as carousel;
import 'demos/like_explosion.dart' as like_explosion;
import 'demos/liquid_submit_button.dart' as liquid_submit;
import 'demos/magnetic_button.dart' as magnetic_button;
import 'demos/runway_cut.dart' as runway;
import 'demos/send_button_rocket.dart' as send_rocket;
import 'demos/theme_switcher.dart' as theme_switcher;
import 'demos/wallet_card_stack.dart' as wallet;

enum DemoId {
  neonCoast,
  minimapGps,
  yearInSound,
  scrambleText,
  liquidBlobLoader,
  jellyButton,
  morphingPlayButton,
  deleteButton,
  airdropTransfer,
  portalNavigation,
  addToCartButton,
  holdToConfirmButton,
  magneticButton,
  likeExplosion,
  sendButtonRocket,
  liquidSubmitButton,
  elasticToggle,
  floatingBubbleNavigation,
  creditCardFlip,
  runwayCut,
  calculatorAi,
  elasticSwipe,
  fluidNavigation,
  gooeyFab,
  holographicCard,
  glassMusicPlayer,
  folderExplosion,
  infiniteCarousel,
  themeSwitcher,
  walletCardStack,
  appStoreDownload,
  dynamicIsland,
}

@immutable
class DemoDefinition {
  const DemoDefinition({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.accent,
    required this.previewAsset,
    required this.builder,
  });

  final DemoId id;
  final int number;
  final String title;
  final String subtitle;
  final String category;
  final Color accent;
  final String previewAsset;
  final Widget Function() builder;

  String get routeName => '/demo/${id.name}';
}

final List<DemoDefinition> demoCatalog = [
  DemoDefinition(
    id: DemoId.neonCoast,
    number: 32,
    title: 'Neon Coast',
    subtitle: 'A sunset loading screen',
    category: 'GAMING',
    accent: const Color(0xFFFF5FA2),
    previewAsset: 'assets/previews/neon_coast.png',
    builder: () => const neon_coast.NeonCoastApp(),
  ),
  DemoDefinition(
    id: DemoId.minimapGps,
    number: 31,
    title: 'Minimap GPS',
    subtitle: 'Drive the route, get paid',
    category: 'GAMING',
    accent: const Color(0xFFB35CFF),
    previewAsset: 'assets/previews/minimap_gps.png',
    builder: () => const minimap.MinimapGpsApp(),
  ),
  DemoDefinition(
    id: DemoId.yearInSound,
    number: 30,
    title: 'Year in Sound',
    subtitle: 'A year-end music recap story',
    category: 'MUSIC',
    accent: const Color(0xFFC6F432),
    previewAsset: 'assets/previews/year_in_sound.png',
    builder: () => const year_in_sound.YearInSoundApp(),
  ),
  DemoDefinition(
    id: DemoId.scrambleText,
    number: 29,
    title: 'Scramble Text',
    subtitle: 'Noise that decodes into words',
    category: 'TEXT',
    accent: const Color(0xFF8FD3FF),
    previewAsset: 'assets/previews/scramble_text.png',
    builder: () => const scramble.ScrambleTextApp(),
  ),
  DemoDefinition(
    id: DemoId.liquidBlobLoader,
    number: 28,
    title: 'Liquid Blob Loader',
    subtitle: 'Blobs that merge and split',
    category: 'LOADERS',
    accent: const Color(0xFFFF9A4C),
    previewAsset: 'assets/previews/liquid_blob_loader.png',
    builder: () => const blob_loader.LiquidBlobLoaderApp(),
  ),
  DemoDefinition(
    id: DemoId.jellyButton,
    number: 27,
    title: 'Jelly Button',
    subtitle: 'Squish it and watch it wobble',
    category: 'MICRO UI',
    accent: const Color(0xFFFF7BB5),
    previewAsset: 'assets/previews/jelly_button.png',
    builder: () => const jelly.JellyButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.morphingPlayButton,
    number: 26,
    title: 'Morphing Play',
    subtitle: 'One button, four moves',
    category: 'MICRO UI',
    accent: const Color(0xFFC8FF52),
    previewAsset: 'assets/previews/morphing_play_button.png',
    builder: () => const morph_play.MorphingPlayButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.deleteButton,
    number: 25,
    title: 'Delete Button',
    subtitle: 'Crumple it, bin it, undo it',
    category: 'MICRO UI',
    accent: const Color(0xFFFF5A4E),
    previewAsset: 'assets/previews/delete_button.png',
    builder: () => const delete_button.DeleteButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.airdropTransfer,
    number: 24,
    title: 'AirDrop Transfer',
    subtitle: 'Drag a photo onto a friend nearby',
    category: 'TRANSFER',
    accent: const Color(0xFF78DAFF),
    previewAsset: 'assets/previews/airdrop_transfer.png',
    builder: () => const transfer.AirDropTransferApp(),
  ),
  DemoDefinition(
    id: DemoId.portalNavigation,
    number: 23,
    title: 'Portal Navigation',
    subtitle: 'A destination opens through light',
    category: 'NAVIGATION',
    accent: const Color(0xFFAF91FF),
    previewAsset: 'assets/previews/portal_navigation.png',
    builder: () => const portal.PortalNavigationApp(),
  ),
  DemoDefinition(
    id: DemoId.addToCartButton,
    number: 22,
    title: 'Add to Cart',
    subtitle: 'A purchase gesture with momentum',
    category: 'MICRO UI',
    accent: const Color(0xFFFFB66E),
    previewAsset: 'assets/previews/add_to_cart_button.png',
    builder: () => const cart.AddToCartButtonApp(),
  ),

  DemoDefinition(
    id: DemoId.holdToConfirmButton,
    number: 21,
    title: 'Hold to Confirm',
    subtitle: 'Commit with deliberate pressure',
    category: 'MICRO UI',
    accent: const Color(0xFFFFCA58),
    previewAsset: 'assets/previews/hold_to_confirm_button.png',
    builder: () => const hold_confirm.HoldToConfirmButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.magneticButton,
    number: 20,
    title: 'Magnetic Button',
    subtitle: 'An action with a field of influence',
    category: 'GESTURE',
    accent: const Color(0xFF74E8F4),
    previewAsset: 'assets/previews/magnetic_button.png',
    builder: () => const magnetic_button.MagneticButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.likeExplosion,
    number: 19,
    title: 'Like Explosion',
    subtitle: 'One heart becomes a constellation',
    category: 'MICRO UI',
    accent: const Color(0xFFFF769F),
    previewAsset: 'assets/previews/like_explosion.png',
    builder: () => const like_explosion.LikeExplosionApp(),
  ),
  DemoDefinition(
    id: DemoId.sendButtonRocket,
    number: 18,
    title: 'Send Rocket',
    subtitle: 'A message escapes gravity',
    category: 'MICRO UI',
    accent: const Color(0xFF9FA9FF),
    previewAsset: 'assets/previews/send_button_rocket.png',
    builder: () => const send_rocket.SendButtonRocketApp(),
  ),
  DemoDefinition(
    id: DemoId.liquidSubmitButton,
    number: 17,
    title: 'Liquid Submit',
    subtitle: 'A send action filled with motion',
    category: 'MICRO UI',
    accent: const Color(0xFF35F2A1),
    previewAsset: 'assets/previews/liquid_submit_button.png',
    builder: () => const liquid_submit.LiquidSubmitButtonApp(),
  ),
  DemoDefinition(
    id: DemoId.elasticToggle,
    number: 16,
    title: 'Elastic Toggle',
    subtitle: 'A control with rubber tension',
    category: 'MICRO UI',
    accent: const Color(0xFFB9FF54),
    previewAsset: 'assets/previews/elastic_toggle.png',
    builder: () => const elastic_toggle.ElasticToggleApp(),
  ),
  DemoDefinition(
    id: DemoId.floatingBubbleNavigation,
    number: 15,
    title: 'Floating Bubble',
    subtitle: 'A carrier orb changes destinations',
    category: 'NAVIGATION',
    accent: const Color(0xFF7C6CFF),
    previewAsset: 'assets/previews/floating_bubble_navigation.png',
    builder: () => const floating_bubble.FloatingBubbleNavigationApp(),
  ),
  DemoDefinition(
    id: DemoId.creditCardFlip,
    number: 14,
    title: 'Credit Card Flip',
    subtitle: 'Two sides, one spring gesture',
    category: 'CARDS',
    accent: const Color(0xFFFC5C65),
    previewAsset: 'assets/previews/credit_card_flip.png',
    builder: () => const credit_card.CreditCardFlipApp(),
  ),
  DemoDefinition(
    id: DemoId.runwayCut,
    number: 13,
    title: 'Runway Cut',
    subtitle: 'Editorial outfit assembly',
    category: 'FASHION',
    accent: const Color(0xFFCC2946),
    previewAsset: 'assets/previews/runway_cut.png',
    builder: () => const runway.RunwayCutApp(),
  ),
  DemoDefinition(
    id: DemoId.calculatorAi,
    number: 12,
    title: 'Calculator AI+',
    subtitle: 'The answer is behind a paywall',
    category: 'PLAYFUL UI',
    accent: const Color(0xFFFFC847),
    previewAsset: 'assets/previews/calculator_ai.png',
    builder: () => const calculator.CalculatorApp(),
  ),
  DemoDefinition(
    id: DemoId.elasticSwipe,
    number: 11,
    title: 'Elastic Swipe',
    subtitle: 'Rubber-band delete interaction',
    category: 'GESTURE',
    accent: const Color(0xFFFF526B),
    previewAsset: 'assets/previews/elastic_swipe.png',
    builder: () => const elastic.ElasticSwipeActionApp(),
  ),
  DemoDefinition(
    id: DemoId.fluidNavigation,
    number: 10,
    title: 'Fluid Navigation',
    subtitle: 'Bezier cutout and spring motion',
    category: 'NAVIGATION',
    accent: const Color(0xFF7E72FF),
    previewAsset: 'assets/previews/fluid_navigation.png',
    builder: () => const fluid.FluidNavBarApp(),
  ),
  DemoDefinition(
    id: DemoId.gooeyFab,
    number: 9,
    title: 'Gooey FAB Menu',
    subtitle: 'Metaball action expansion',
    category: 'NAVIGATION',
    accent: const Color(0xFF67E4C2),
    previewAsset: 'assets/previews/gooey_fab.png',
    builder: () => const gooey.GooeyFabMenuApp(),
  ),
  DemoDefinition(
    id: DemoId.holographicCard,
    number: 8,
    title: 'Holographic Card',
    subtitle: 'Tilt, depth, and spectral shine',
    category: 'DEPTH',
    accent: const Color(0xFF63D9FF),
    previewAsset: 'assets/previews/holographic_card.png',
    builder: () => const holographic.Holographic3DCardApp(),
  ),
  DemoDefinition(
    id: DemoId.glassMusicPlayer,
    number: 7,
    title: 'Glass Music Player',
    subtitle: 'Frosted lock-screen playback',
    category: 'MUSIC',
    accent: const Color(0xFFB07CFF),
    previewAsset: 'assets/previews/glass_music_player.png',
    builder: () => const glass.GlassMusicPlayerApp(),
  ),
  DemoDefinition(
    id: DemoId.folderExplosion,
    number: 6,
    title: 'Folder Explosion',
    subtitle: 'Files burst into physical space',
    category: 'PHYSICS',
    accent: const Color(0xFFE6A84D),
    previewAsset: 'assets/previews/folder_explosion.png',
    builder: () => const folder.FolderExplosionApp(),
  ),
  DemoDefinition(
    id: DemoId.infiniteCarousel,
    number: 5,
    title: 'Infinite Carousel',
    subtitle: 'Editorial cards with endless depth',
    category: 'CAROUSEL',
    accent: const Color(0xFF4F9E88),
    previewAsset: 'assets/previews/infinite_carousel.png',
    builder: () => const carousel.InfiniteCarouselApp(),
  ),
  DemoDefinition(
    id: DemoId.themeSwitcher,
    number: 4,
    title: 'Theme Switcher',
    subtitle: 'Day folds into night',
    category: 'MICRO UI',
    accent: const Color(0xFFFFB84D),
    previewAsset: 'assets/previews/theme_switcher.png',
    builder: () => const theme_switcher.ThemeSwitcherApp(),
  ),
  DemoDefinition(
    id: DemoId.walletCardStack,
    number: 3,
    title: 'Wallet Card Stack',
    subtitle: 'Native-feeling depth and focus',
    category: 'CARDS',
    accent: const Color(0xFF5B8CFF),
    previewAsset: 'assets/previews/wallet_card_stack.png',
    builder: () => const wallet.WalletCardStackApp(),
  ),
  DemoDefinition(
    id: DemoId.appStoreDownload,
    number: 2,
    title: 'App Store Download',
    subtitle: 'Get, progress, install, open',
    category: 'MICRO UI',
    accent: const Color(0xFF1687FF),
    previewAsset: 'assets/previews/app_store_download.png',
    builder: () => const app_store.AppStoreDownloadApp(),
  ),
  DemoDefinition(
    id: DemoId.dynamicIsland,
    number: 1,
    title: 'Dynamic Island',
    subtitle: 'Compact flight activity expansion',
    category: 'SYSTEM UI',
    accent: const Color(0xFF24C2FF),
    previewAsset: 'assets/previews/dynamic_island.png',
    builder: () => const dynamic_island.DynamicIslandApp(),
  ),
];
