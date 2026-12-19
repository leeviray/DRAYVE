import 'dart:ui'
    show
        ImageFilter;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart'
    show
        kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide
        AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drayve/data/data.dart';
import 'package:shimmer/shimmer.dart';
import 'package:drayve/providers/favorite_provider.dart';
import 'package:drayve/widgets/driver_card.dart';
import 'package:drayve/widgets/animated_background.dart';
import 'package:drayve/widgets/smooth_scroll.dart';
import 'package:drayve/widgets/interactive.dart';
import 'package:drayve/widgets/drayve_page_route.dart';
import 'package:drayve/widgets/custom_navbar.dart';
import 'package:drayve/widgets/user_avatar.dart';
import 'package:drayve/models/statistik.dart';
import 'package:drayve/pages/aboutme_page.dart';
import 'package:drayve/pages/teams_page.dart';
import 'package:drayve/pages/schedule_page.dart';
import 'package:drayve/pages/login_signup_page.dart';
import 'package:drayve/pages/profile_page.dart';
import 'package:drayve/providers/auth_provider.dart';
import 'package:drayve/services/api_services.dart';

class LandingPage
    extends
        StatefulWidget {
  const LandingPage({super.key});

  @override
  State<
    LandingPage
  >
  createState() => _LandingPageState();
}

class _LandingPageState
    extends
        State<
          LandingPage
        > {
  String _activeMenu = '';
  String _selectedTeam = 'All';
  String _searchQuery = '';
  String? _hoveredMenu;

  // STATE BARU UNTUK DROPDOWN MOBILE
  bool _isMobileMenuOpen = false;

  final GlobalKey<
    ScaffoldState
  >
  _scaffoldKey =
      GlobalKey<
        ScaffoldState
      >();

  /// Kerangka shimmer pada daftar pembalap hanya tampil saat halaman utama
  /// pertama kali dibuka (sekali per sesi app).
  static bool _hasShownSkeleton = false;
  static const Duration _skeletonDuration = Duration(
    milliseconds: 900,
  );
  bool _isLoading = !_hasShownSkeleton;

  late final SmoothScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  // RATING POPUP STATE
  int _menuNavigationCount = 0;
  bool _ratingAlreadySubmitted = false;
  bool _ratingDialogOpen = false;
  bool _ratingStatusLoaded = false;
  late final Future<
    void
  >
  _ratingStatusFuture;
  Offset? _mobileTapDownPos;
  DateTime? _lastMobileTapRecorded;

  static const String _ratingCountKey = 'drayve_rating_count';
  static const String _ratingDoneKey = 'drayve_rating_done';
  static const String _ratingDeferredKey = 'drayve_rating_deferred';

  static const List<
    String
  >
  _teams = [
    'All',
    'Ferrari',
    'Mercedes',
    'McLaren',
    'Red Bull',
    'Aston',
    'Williams',
    'Audi',
    'Haas',
    'Alpine',
    'Racing Bulls',
    'Cadillac',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = SmoothScrollController();
    _ratingStatusFuture = _loadRatingStatus();
    if (_isLoading) {
      Future.delayed(
        _skeletonDuration,
        () {
          if (!mounted) return;
          _hasShownSkeleton = true;
          setState(
            () => _isLoading = false,
          );
        },
      );
    }
    _syncDrivers();
  }

  Future<
    void
  >
  _loadRatingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _menuNavigationCount =
          prefs.getInt(
            _ratingCountKey,
          ) ??
          0;
      _ratingAlreadySubmitted =
          prefs.getBool(
            _ratingDoneKey,
          ) ??
          false;
    } catch (
      _
    ) {
      _menuNavigationCount = 0;
      _ratingAlreadySubmitted = false;
    } finally {
      _ratingStatusLoaded = true;
    }
  }

  void _onMobilePointerDown(
    PointerDownEvent e,
  ) {
    if (kIsWeb ||
        _ratingDialogOpen ||
        _ratingAlreadySubmitted)
      return;
    _mobileTapDownPos = e.position;
  }

  void _onMobilePointerUp(
    PointerUpEvent e,
  ) {
    if (kIsWeb ||
        _ratingDialogOpen ||
        _ratingAlreadySubmitted)
      return;
    final down = _mobileTapDownPos;
    _mobileTapDownPos = null;
    if (down ==
            null ||
        (e.position -
                    down)
                .distance >=
            18)
      return;
    final now = DateTime.now();
    if (_lastMobileTapRecorded !=
            null &&
        now
                .difference(
                  _lastMobileTapRecorded!,
                )
                .inMilliseconds <
            350) {
      return;
    }
    _lastMobileTapRecorded = now;
    _recordMenuNavigation();
  }

  Future<
    void
  >
  _recordMenuNavigation() async {
    await _ratingStatusFuture;
    if (!_ratingStatusLoaded ||
        _ratingAlreadySubmitted ||
        !mounted)
      return;

    _menuNavigationCount++;
    int deferredUntil = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_ratingAlreadySubmitted ||
          !mounted)
        return;
      await prefs.setInt(
        _ratingCountKey,
        _menuNavigationCount,
      );
      deferredUntil =
          prefs.getInt(
            _ratingDeferredKey,
          ) ??
          0;
    } catch (
      _
    ) {}

    if (_menuNavigationCount <
        10)
      return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (now >=
            deferredUntil &&
        mounted &&
        !_ratingDialogOpen) {
      await _showRatingDialog();
    }
  }

  Future<
    void
  >
  _showRatingDialog() async {
    if (_ratingDialogOpen ||
        !mounted)
      return;

    _ratingDialogOpen = true;

    final commentController = TextEditingController();
    int selectedRating = 0;
    bool isSubmitting = false;
    String? errorMessage;

    try {
      await showDialog<
        void
      >(
        context: context,
        barrierDismissible: false,
        builder:
            (
              dialogContext,
            ) {
              return StatefulBuilder(
                builder:
                    (
                      context,
                      setDialogState,
                    ) {
                      return AlertDialog(
                        backgroundColor: const Color(
                          0xFF15151E,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            20,
                          ),
                          side: const BorderSide(
                            color: Colors.white12,
                          ),
                        ),
                        titlePadding: const EdgeInsets.fromLTRB(
                          24,
                          24,
                          24,
                          8,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(
                          24,
                          8,
                          24,
                          20,
                        ),
                        title: Center(
                          child: Text(
                            'Enjoying DRAYVE?',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        content: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 420,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Give us your rating!',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white70,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    5,
                                    (
                                      index,
                                    ) {
                                      return IconButton(
                                        onPressed: isSubmitting
                                            ? null
                                            : () {
                                                setDialogState(() {
                                                  selectedRating =
                                                      index +
                                                      1;
                                                });
                                              },
                                        icon: Icon(
                                          index <
                                                  selectedRating
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          color: const Color(
                                            0xFFFFC107,
                                          ),
                                          size: 36,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: commentController,
                                  maxLines: 3,
                                  maxLength: 1000,
                                  onTapOutside: (_) => FocusManager
                                      .instance
                                      .primaryFocus
                                      ?.unfocus(),
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Your feedback (optional)',
                                    hintStyle: GoogleFonts.montserrat(
                                      color: Colors.white38,
                                      fontSize: 13,
                                    ),
                                    counterStyle: GoogleFonts.montserrat(
                                      color: Colors.white38,
                                      fontSize: 11,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(
                                      alpha: 0.05,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        12,
                                      ),
                                      borderSide: const BorderSide(
                                        color: Colors.white24,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        12,
                                      ),
                                      borderSide: const BorderSide(
                                        color: Color(
                                          0xFFE8002D,
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                                if (errorMessage !=
                                    null) ...[
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.montserrat(
                                      color: Colors.redAccent,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                                const SizedBox(
                                  height: 16,
                                ),
                                AnimatedSize(
                                  duration: const Duration(
                                    milliseconds: 220,
                                  ),
                                  curve: Curves.easeOutCubic,
                                  child:
                                      selectedRating >
                                          0
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: isSubmitting
                                                  ? null
                                                  : () async {
                                                      setDialogState(() {
                                                        isSubmitting = true;
                                                        errorMessage = null;
                                                      });

                                                      try {
                                                        final auth = FirebaseAuth.instance;
                                                        User? user = auth.currentUser;
                                                        if (user ==
                                                            null) {
                                                          await Navigator.push(
                                                            dialogContext,
                                                            DrayvePageRoute(
                                                              builder: (
                                                                _,
                                                              ) => const AuthPage(),
                                                            ),
                                                          );
                                                          user = auth.currentUser;
                                                          if (user ==
                                                              null) {
                                                            if (dialogContext.mounted) {
                                                              setDialogState(() {
                                                                isSubmitting = false;
                                                              });
                                                            }
                                                            return;
                                                          }
                                                        }

                                                        await FirebaseFirestore.instance
                                                            .collection(
                                                              'app_ratings',
                                                            )
                                                            .add({
                                                              'rating': selectedRating,
                                                              'comment': commentController.text.trim(),
                                                              'userId': user.uid,
                                                              'createdAt': FieldValue.serverTimestamp(),
                                                            });

                                                        try {
                                                          final prefs = await SharedPreferences.getInstance();
                                                          await prefs.setBool(
                                                            _ratingDoneKey,
                                                            true,
                                                          );
                                                        } catch (
                                                          _
                                                        ) {}

                                                        _ratingAlreadySubmitted = true;

                                                        if (dialogContext.mounted) {
                                                          Navigator.pop(
                                                            dialogContext,
                                                          );
                                                        }
                                                        if (mounted) {
                                                          ScaffoldMessenger.of(
                                                            this.context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Thank you for your feedback!',
                                                                style: GoogleFonts.montserrat(),
                                                              ),
                                                              backgroundColor: const Color(
                                                                0xFF218838,
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      } catch (
                                                        e
                                                      ) {
                                                        if (dialogContext.mounted) {
                                                          setDialogState(() {
                                                            isSubmitting = false;
                                                            errorMessage = e is FirebaseException
                                                                ? 'Firebase error (${e.code}): ${e.message ?? 'Please try again.'}'
                                                                : 'Could not submit rating: $e';
                                                          });
                                                        }
                                                      }
                                                    },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFFE8002D,
                                                ),
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(
                                                  vertical: 14,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(
                                                    30,
                                                  ),
                                                ),
                                              ),
                                              child: isSubmitting
                                                  ? const SizedBox(
                                                      width: 18,
                                                      height: 18,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : Text(
                                                      'SUBMIT',
                                                      style: GoogleFonts.montserrat(
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 1.2,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                Center(
                                  child: TextButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            try {
                                              final prefs = await SharedPreferences.getInstance();
                                              final deferredUntil = DateTime.now()
                                                  .add(
                                                    const Duration(
                                                      days: 7,
                                                    ),
                                                  )
                                                  .millisecondsSinceEpoch;
                                              await prefs.setInt(
                                                _ratingDeferredKey,
                                                deferredUntil,
                                              );
                                            } catch (
                                              _
                                            ) {}

                                            if (dialogContext.mounted) {
                                              Navigator.pop(
                                                dialogContext,
                                              );
                                            }
                                          },
                                    child: Text(
                                      'Maybe Later',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.white60,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
              );
            },
      );
    } finally {
      _ratingDialogOpen = false;
      // Tunda dispose hingga animasi tutup dialog selesai agar TextField tidak crash.
      Future.delayed(
        const Duration(
          milliseconds: 350,
        ),
        commentController.dispose,
      );
    }
  }

  Future<
    void
  >
  _syncDrivers() async {
    await ApiService().syncDriversWithApis(
      listPembalap,
    );
    if (mounted) {
      setState(
        () {},
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _reloadPage() {
    setState(() {
      _activeMenu = '';
      _selectedTeam = 'All';
      _searchQuery = '';
      _searchController.clear();
      _isMobileMenuOpen = false; // Tutup menu saat reload
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(
          milliseconds: 450,
        ),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<
    void
  >
  _requireLogin() async {
    final result = await Navigator.push(
      context,
      DrayvePageRoute(
        builder: (
          context,
        ) => const AuthPage(),
      ),
    );

    if (result ==
            true &&
        mounted) {
      setState(
        () {},
      );
    }
  }

  List<
    Statistik
  >
  _getFilteredDrivers() {
    Iterable<
      Statistik
    >
    drivers = listPembalap;

    final favoriteProvider = context
        .watch<
          FavoriteProvider
        >();

    if (_activeMenu ==
        'Favorite') {
      drivers = drivers.where(
        (
          d,
        ) => favoriteProvider.isFavorite(
          d.nama,
        ),
      );
    }

    if (_selectedTeam !=
        'All') {
      final teamLower = _selectedTeam.toLowerCase();
      drivers = drivers.where(
        (
          d,
        ) => d.tim.toLowerCase().contains(
          teamLower,
        ),
      );
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      drivers = drivers.where(
        (
          d,
        ) =>
            d.nama.toLowerCase().contains(
              q,
            ) ||
            d.tim.toLowerCase().contains(
              q,
            ) ||
            d.nomorMobil.toString().contains(
              q,
            ),
      );
    }

    return drivers.toList();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final double screenWidth = MediaQuery.of(
      context,
    ).size.width;
    final bool isMobile =
        screenWidth <
        800;
    final int crossAxisCount =
        screenWidth >
            1200
        ? 3
        : (screenWidth >
                  800
              ? 2
              : 1);
    final double hPadding = isMobile
        ? 20.0
        : 40.0;
    final double vPadding = isMobile
        ? 16.0
        : 24.0;
    final double cardAspectRatio = isMobile
        ? 1.2
        : 1.8;

    final List<
      Statistik
    >
    displayedDrivers = _getFilteredDrivers();

    // Android/iOS: navigasi bawah (bottom bar) menggantikan menu hamburger.
    final bool useBottomNav =
        isMobile &&
        !kIsWeb;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      bottomNavigationBar: useBottomNav
          ? _buildBottomNav()
          : null,
      extendBody: useBottomNav,
      // endDrawer dihapus sepenuhnya
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: kIsWeb
            ? null
            : _onMobilePointerDown,
        onPointerUp: kIsWeb
            ? null
            : _onMobilePointerUp,
        child: Stack(
          children: [
            const Positioned.fill(
              child: AnimatedBackground(),
            ),
            SafeArea(
              bottom: !useBottomNav,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopNavbar(
                    isMobile,
                    hPadding,
                    vPadding,
                  ),

                  // AREA KONTEN & DROPDOWN
                  Expanded(
                    child: Stack(
                      children: [
                        // 1. KONTEN HALAMAN
                        AnimatedSwitcher(
                          duration: const Duration(
                            milliseconds: 320,
                          ),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child:
                              _activeMenu ==
                                  'Teams'
                              ? const TeamsPage(
                                  key: ValueKey(
                                    'teams_view',
                                  ),
                                )
                              : _activeMenu ==
                                    'Schedule'
                              ? const SchedulePage(
                                  key: ValueKey(
                                    'schedule_view',
                                  ),
                                )
                              : _activeMenu ==
                                    'About'
                              ? SingleChildScrollView(
                                  key: const ValueKey(
                                    'about_view',
                                  ),
                                  controller: _scrollController,
                                  padding: EdgeInsets.fromLTRB(
                                    hPadding,
                                    12.0,
                                    hPadding,
                                    useBottomNav
                                        ? 110.0
                                        : 12.0,
                                  ),
                                  child: const AboutMePage(),
                                )
                              : CustomScrollView(
                                  key: ValueKey(
                                    'drivers_view_$_activeMenu',
                                  ),
                                  controller: _scrollController,
                                  cacheExtent: kIsWeb ? null : 500,
                                  slivers: [
                                    SliverPadding(
                                      padding: EdgeInsets.fromLTRB(
                                        hPadding,
                                        16.0,
                                        hPadding,
                                        8.0,
                                      ),
                                      sliver: SliverToBoxAdapter(
                                        child: _buildHeroAndFilters(
                                          isMobile,
                                          displayedDrivers.length,
                                        ),
                                      ),
                                    ),
                                    if (displayedDrivers.isEmpty)
                                      SliverFillRemaining(
                                        hasScrollBody: false,
                                        child: _buildEmptyState(),
                                      )
                                    else
                                      SliverPadding(
                                        padding: EdgeInsets.fromLTRB(
                                          hPadding,
                                          8.0,
                                          hPadding,
                                          useBottomNav
                                              ? 110.0
                                              : 48.0,
                                        ),
                                        sliver: SliverGrid(
                                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: crossAxisCount,
                                            crossAxisSpacing: isMobile
                                                ? 16
                                                : 24,
                                            mainAxisSpacing: isMobile
                                                ? 16
                                                : 24,
                                            childAspectRatio: cardAspectRatio,
                                          ),
                                          delegate: SliverChildBuilderDelegate(
                                            addAutomaticKeepAlives: false,
                                            (
                                              context,
                                              index,
                                            ) {
                                              if (_isLoading) {
                                                return Shimmer.fromColors(
                                                  baseColor: Colors.white10,
                                                  highlightColor: Colors.white24,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(
                                                        20,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }
                                              final currentDriver = displayedDrivers[index];
                                              return RevealOnce(
                                                key: ValueKey(
                                                  currentDriver.id,
                                                ),
                                                id: 'card_${currentDriver.id}',
                                                delay: Duration(
                                                  milliseconds:
                                                      (index %
                                                          6) *
                                                      55,
                                                ),
                                                child: DriverCard(
                                                  driver: currentDriver,
                                                ),
                                              );
                                            },
                                            childCount: displayedDrivers.length,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),

                        // 2. OVERLAY GELAP (KLIK UNTUK TUTUP MENU)
                        if (isMobile &&
                            !useBottomNav)
                          Positioned.fill(
                            child: IgnorePointer(
                              ignoring: !_isMobileMenuOpen,
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _isMobileMenuOpen = false,
                                ),
                                child: AnimatedOpacity(
                                  duration: const Duration(
                                    milliseconds: 300,
                                  ),
                                  opacity: _isMobileMenuOpen
                                      ? 1.0
                                      : 0.0,
                                  child: Container(
                                    color: Colors.black.withOpacity(
                                      0.6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // 3. ANIMATED DROPDOWN MENU
                        if (isMobile &&
                            !useBottomNav)
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: hPadding,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  24,
                                ),
                                child: AdaptiveGlass(
                                  padding: EdgeInsets.zero,
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                      milliseconds: 350,
                                    ),
                                    curve: Curves.easeOutCubic,
                                    height: _isMobileMenuOpen
                                        ? 330.0
                                        : 0.0,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.white.withOpacity(
                                          0.22,
                                        ),
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        24,
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      physics: const NeverScrollableScrollPhysics(),
                                      child: Column(
                                        children: [
                                          _buildDropdownItem(
                                            'Drivers',
                                            '',
                                            Icons.sports_motorsports_outlined,
                                          ),
                                          _buildDropdownItem(
                                            'Favorite',
                                            'Favorite',
                                            Icons.star_border,
                                          ),
                                          _buildDropdownItem(
                                            'Teams',
                                            'Teams',
                                            Icons.groups_outlined,
                                          ),
                                          _buildDropdownItem(
                                            'Schedule',
                                            'Schedule',
                                            Icons.calendar_month_outlined,
                                          ),
                                          _buildDropdownItem(
                                            'About',
                                            'About',
                                            Icons.info_outline,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopNavbar(
    bool isMobile,
    double hPadding,
    double vPadding,
  ) {
    return GlassNavbar(
      margin: EdgeInsets.fromLTRB(
        hPadding,
        isMobile
            ? 8
            : 12,
        hPadding,
        8,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 18
            : 28,
        vertical: vPadding,
      ),
      borderRadius: isMobile
          ? 24
          : 32,
      child: isMobile
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HoverScale(
                  onTap: _reloadPage,
                  child: const Text(
                    'DRAYVE',
                    style: TextStyle(
                      fontFamily: 'Ethnocentric',
                      fontStyle: FontStyle.italic,
                      fontSize: 20,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // TOMBOL HAMBURGER DENGAN ANIMASI ROTASI (hanya Web)
                        if (kIsWeb) ...[
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: AnimatedSwitcher(
                              duration: const Duration(
                                milliseconds: 300,
                              ),
                              transitionBuilder:
                                  (
                                    child,
                                    anim,
                                  ) => RotationTransition(
                                    turns:
                                        child.key ==
                                            const ValueKey(
                                              'close',
                                            )
                                        ? Tween<
                                                double
                                              >(
                                                begin: 0.5,
                                                end: 1,
                                              )
                                              .animate(
                                                anim,
                                              )
                                        : Tween<
                                                double
                                              >(
                                                begin: 0.5,
                                                end: 1,
                                              )
                                              .animate(
                                                anim,
                                              ),
                                    child: FadeTransition(
                                      opacity: anim,
                                      child: child,
                                    ),
                                  ),
                              child: Icon(
                                _isMobileMenuOpen
                                    ? Icons.close
                                    : Icons.menu,
                                key: ValueKey(
                                  _isMobileMenuOpen
                                      ? 'close'
                                      : 'menu',
                                ),
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _isMobileMenuOpen = !_isMobileMenuOpen;
                              });
                            },
                          ),
                          const SizedBox(
                            width: 6,
                          ),
                        ],
                        _buildHeaderAction(
                          isMobile,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: HoverScale(
                        scale: 1.03,
                        onTap: _reloadPage,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DRAYVE',
                              style: TextStyle(
                                fontFamily: 'Ethnocentric',
                                fontStyle: FontStyle.italic,
                                fontSize: 32,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'F1 Drivers Hub Community',
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                color: Colors.white70,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildNavMenu(
                      'Drivers',
                      '',
                    ),
                    const SizedBox(
                      width: 32,
                    ),
                    _buildNavMenu(
                      'Favorite',
                      'Favorite',
                    ),
                    const SizedBox(
                      width: 32,
                    ),
                    _buildNavMenu(
                      'Teams',
                      'Teams',
                    ),
                    const SizedBox(
                      width: 32,
                    ),
                    _buildNavMenu(
                      'Schedule',
                      'Schedule',
                    ),
                    const SizedBox(
                      width: 32,
                    ),
                    _buildNavMenu(
                      'About',
                      'About',
                    ),
                  ],
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: _buildHeaderAction(
                        isMobile,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // BOTTOM NAVIGATION (Android/iOS)
  Future<
    void
  >
  _onBottomNavTap(
    String menuKey,
  ) async {
    if (menuKey ==
            'Favorite' &&
        !context
            .read<
              AuthProvider
            >()
            .isLoggedIn) {
      await _requireLogin();
      return;
    }
    if (_activeMenu !=
        menuKey) {
      setState(
        () => _activeMenu = menuKey,
      );
    }
  }

  Widget _buildBottomNav() {
    const items =
        <
          (
            String,
            String,
            IconData,
            IconData,
          )
        >[
          (
            'Drivers',
            '',
            Icons.sports_motorsports_outlined,
            Icons.sports_motorsports,
          ),
          (
            'Teams',
            'Teams',
            Icons.groups_outlined,
            Icons.groups,
          ),
          (
            'Schedule',
            'Schedule',
            Icons.calendar_month_outlined,
            Icons.calendar_month,
          ),
          (
            'Favorite',
            'Favorite',
            Icons.star_border_rounded,
            Icons.star_rounded,
          ),
          (
            'About',
            'About',
            Icons.info_outline_rounded,
            Icons.info_rounded,
          ),
        ];

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          14,
          0,
          14,
          12,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            28,
          ),
          border: Border.all(
            color: Colors.white.withValues(
              alpha: 0.2,
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            28,
          ),
          child: RepaintBoundary(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 14,
                sigmaY: 14,
              ),
              child: Container(
                height: 74,
                color: Colors.black.withValues(
                  alpha: 0.22,
                ),
                child: Row(
                  children: [
                    for (final item in items)
                      Expanded(
                        child: _buildBottomNavItem(
                          item.$1,
                          item.$2,
                          item.$3,
                          item.$4,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    String label,
    String menuKey,
    IconData icon,
    IconData selectedIcon,
  ) {
    final bool isSelected =
        _activeMenu ==
        menuKey;
    final color = isSelected
        ? const Color(
            0xFFE8002D,
          )
        : Colors.white70;
    return InkWell(
      onTap: () => _onBottomNavTap(
        menuKey,
      ),
      borderRadius: BorderRadius.circular(
        28,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected
                ? selectedIcon
                : icon,
            color: color,
            size: 27,
          ),
          const SizedBox(
            height: 4,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: GoogleFonts.montserrat(
                color: color,
                fontSize: 11.5,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET ITEM DROPDOWN MENU
  Widget _buildDropdownItem(
    String label,
    String menuKey,
    IconData icon,
  ) {
    final bool isSelected =
        _activeMenu ==
        menuKey;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _isMobileMenuOpen = false;
          });
          if (menuKey ==
                  'Favorite' &&
              !context
                  .read<
                    AuthProvider
                  >()
                  .isLoggedIn) {
            _requireLogin();
            return;
          }
          Future.delayed(
            const Duration(
              milliseconds: 150,
            ),
            () {
              if (_activeMenu !=
                  menuKey) {
                setState(() {
                  _activeMenu = menuKey;
                });
                _recordMenuNavigation();
              }
            },
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(
                  0.05,
                ),
              ),
            ),
            color: isSelected
                ? Colors.white.withOpacity(
                    0.05,
                  )
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? const Color(
                        0xFFE10600,
                      )
                    : Colors.white70,
                size: 24,
              ),
              const SizedBox(
                width: 16,
              ),
              Text(
                label,
                style: GoogleFonts.montserrat(
                  color: isSelected
                      ? Colors.white
                      : Colors.white70,
                  fontSize: 16,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroAndFilters(
    bool isMobile,
    int totalShown,
  ) {
    final searchBox = SizedBox(
      width: isMobile
          ? double.infinity
          : 320,
      height: 38,
      child: TextField(
        controller: _searchController,
        onTapOutside: (_) =>
            FocusManager.instance.primaryFocus?.unfocus(),
        onChanged:
            (
              value,
            ) => setState(
              () => _searchQuery = value,
            ),
        style: GoogleFonts.montserrat(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Search driver, team, or #no...',
          hintStyle: GoogleFonts.montserrat(
            color: Colors.white54,
            fontSize: 12.5,
            letterSpacing: 0.4,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Colors.white70,
            size: 19,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white70,
                    size: 17,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(
                      () => _searchQuery = '',
                    );
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white.withOpacity(
            0.08,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              30,
            ),
            borderSide: BorderSide(
              color: Colors.white.withOpacity(
                0.16,
              ),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              30,
            ),
            borderSide: const BorderSide(
              color: Color(
                0xFFE10600,
              ),
              width: 1.5,
            ),
          ),
        ),
      ),
    );

    final filterChips = SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _teams.length,
        separatorBuilder:
            (
              _,
              __,
            ) => const SizedBox(
              width: 8,
            ),
        itemBuilder:
            (
              context,
              index,
            ) {
              final team = _teams[index];
              final isSelected =
                  _selectedTeam ==
                  team;
              return HoverScale(
                scale: 1.05,
                onTap: () => setState(
                  () => _selectedTeam = team,
                ),
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 200,
                  ),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(
                            0xFFE10600,
                          )
                        : Colors.white.withOpacity(
                            0.08,
                          ),
                    borderRadius: BorderRadius.circular(
                      20,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? Colors.white.withOpacity(
                              0.65,
                            )
                          : Colors.white.withOpacity(
                              0.14,
                            ),
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(
                                0x66E10600,
                              ),
                              blurRadius: 12,
                              offset: Offset(
                                0,
                                3,
                              ),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      team.toUpperCase(),
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),
              );
            },
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: isMobile
                  ? 24
                  : 32,
              margin: const EdgeInsets.only(
                right: 12,
              ),
              decoration: BoxDecoration(
                color: const Color(
                  0xFFE10600,
                ),
                borderRadius: BorderRadius.circular(
                  4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(
                      0x88E10600,
                    ),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            Text(
              _activeMenu ==
                      'Favorite'
                  ? 'FAVORITE DRIVERS'
                  : 'F1 DRIVERS 2026',
              style: GoogleFonts.montserrat(
                fontSize: isMobile
                    ? 24
                    : 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 6,
        ),
        Text(
          _activeMenu ==
                  'Favorite'
              ? 'Your personal paddock heroes ($totalShown drivers)'
              : 'Find your favorite drivers for the 2026 season ($totalShown drivers)',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(
          height: 18,
        ),
        if (isMobile) ...[
          searchBox,
          const SizedBox(
            height: 12,
          ),
          filterChips,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              searchBox,
              const SizedBox(
                width: 14,
              ),
              Expanded(
                child: filterChips,
              ),
            ],
          ),
        SizedBox(
          height: isMobile
              ? 12
              : 18,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final isFavEmpty =
        _activeMenu ==
            'Favorite' &&
        _selectedTeam ==
            'All' &&
        _searchQuery.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 48.0,
        horizontal: 24.0,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFavEmpty
                  ? Icons.star_border_rounded
                  : Icons.sports_motorsports_outlined,
              color: Colors.white38,
              size: 56,
            ),
            const SizedBox(
              height: 14,
            ),
            Text(
              isFavEmpty
                  ? "No favorite drivers yet.\nClick the star icon on a driver's card to add them here!"
                  : "No drivers match your filter.\nTry choosing another team or clearing the search.",
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                color: Colors.white60,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            if (!isFavEmpty) ...[
              const SizedBox(
                height: 16,
              ),
              HoverScale(
                onTap: () {
                  _searchController.clear();
                  setState(() {
                    _selectedTeam = 'All';
                    _searchQuery = '';
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFE10600,
                    ),
                    borderRadius: BorderRadius.circular(
                      20,
                    ),
                  ),
                  child: Text(
                    'RESET FILTER',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavMenu(
    String label,
    String menuKey,
  ) {
    final bool isSelected =
        _activeMenu ==
        menuKey;
    final bool isHovered =
        _hoveredMenu ==
        label;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter:
          (
            _,
          ) => setState(
            () => _hoveredMenu = label,
          ),
      onExit:
          (
            _,
          ) => setState(
            () => _hoveredMenu = null,
          ),
      child: GestureDetector(
        onTap: () {
          if (menuKey ==
                  'Favorite' &&
              !context
                  .read<
                    AuthProvider
                  >()
                  .isLoggedIn) {
            _requireLogin();
            return;
          }
          if (_activeMenu !=
              menuKey) {
            setState(() {
              _activeMenu = menuKey;
            });
            _recordMenuNavigation();
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(
                milliseconds: 180,
              ),
              style: GoogleFonts.montserrat(
                color:
                    isSelected ||
                        isHovered
                    ? Colors.white
                    : Colors.white70,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
              child: Text(
                label,
              ),
            ),
            const SizedBox(
              height: 5,
            ),
            AnimatedContainer(
              duration: const Duration(
                milliseconds: 220,
              ),
              curve: Curves.easeOutCubic,
              height: 3,
              width: isSelected
                  ? 44
                  : (isHovered
                        ? 24
                        : 0),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(
                        0xFFE10600,
                      )
                    : Colors.white70,
                borderRadius: BorderRadius.circular(
                  2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderAction(
    bool isMobile,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HoverScale(
          onTap: _showRatingDialog,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(
                  0xFFE10600,
                ),
                width: 1.8,
              ),
              borderRadius: BorderRadius.circular(
                6,
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 12
                  : 20,
              vertical: isMobile
                  ? 6
                  : 10,
            ),
            child: Text(
              'RATING',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isMobile
                    ? 11
                    : 14,
                letterSpacing: isMobile
                    ? 0.8
                    : 1.3,
              ),
            ),
          ),
        ),
        SizedBox(
          width: isMobile
              ? 8
              : 14,
        ),
        _buildAccountAction(
          isMobile,
        ),
      ],
    );
  }

  Widget _buildAccountAction(
    bool isMobile,
  ) {
    final authProvider = context
        .watch<
          AuthProvider
        >();
    if (authProvider.isLoggedIn) {
      final double avatarSize = isMobile ? 40 : 48;
      return HoverScale(
        onTap: () async {
          await Navigator.push(
            context,
            DrayvePageRoute(
              builder: (context) => const ProfilePage(),
            ),
          );
          if (mounted) setState(() {});
        },
        child: Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFE8002D),
              width: 2,
            ),
          ),
          child: authProvider.isProfileLoading &&
                  authProvider.photoBytes == null &&
                  (authProvider.photoUrl == null ||
                      authProvider.photoUrl!.isEmpty)
              ? ClipOval(
                  child: Shimmer.fromColors(
                    baseColor: Colors.white10,
                    highlightColor: Colors.white24,
                    child: Container(color: Colors.white),
                  ),
                )
              : UserAvatar(
                  photoBytes: authProvider.photoBytes,
                  photoUrl: authProvider.photoUrl,
                  size: avatarSize,
                  backgroundColor: Colors.white12,
                  iconSize: isMobile ? 24 : 30,
                ),
        ),
      );
    } else {
      return HoverScale(
        onTap: _requireLogin,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.white,
              width: 1.8,
            ),
            borderRadius: BorderRadius.circular(
              6,
            ),
            image: const DecorationImage(
              image: AssetImage(
                'assets/images/TBlogin.webp',
              ),
              fit: BoxFit.cover,
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile
                ? 16
                : 34,
            vertical: isMobile
                ? 6
                : 10,
          ),
          child: Text(
            'LOGIN',
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isMobile
                  ? 12
                  : 14,
              letterSpacing: isMobile
                  ? 1.0
                  : 1.5,
            ),
          ),
        ),
      );
    }
  }
}
