import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Banner inferior discreto para las pantallas principales de usuarios Free.
///
/// Los valores predeterminados son unidades de prueba oficiales de Google.
/// En producción, proporciona los IDs reales con `--dart-define`.
class SubtleBannerAd extends StatefulWidget {
  const SubtleBannerAd({super.key});

  @override
  State<SubtleBannerAd> createState() => _SubtleBannerAdState();
}

class _SubtleBannerAdState extends State<SubtleBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _adUnitId {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const String.fromEnvironment(
          'ADMOB_ANDROID_BANNER_ID',
          defaultValue: 'ca-app-pub-3940256099942544/6300978111',
        );
      case TargetPlatform.iOS:
        return const String.fromEnvironment(
          'ADMOB_IOS_BANNER_ID',
          defaultValue: 'ca-app-pub-3940256099942544/2934735716',
        );
      default:
        throw UnsupportedError(
            'Los banners solo estan disponibles en Android e iOS.');
    }
  }

  @override
  void initState() {
    super.initState();
    if (_isSupported) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    final ad = BannerAd(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (loadedAd) {
          if (!mounted) {
            loadedAd.dispose();
            return;
          }
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (failedAd, error) {
          failedAd.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
          }
        },
      ),
    );

    _bannerAd = ad;
    ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_isSupported || !_isLoaded || ad == null) {
      return const SizedBox.shrink();
    }

    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ),
      ),
    );
  }
}
