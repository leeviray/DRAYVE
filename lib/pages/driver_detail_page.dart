import 'dart:ui'
    show
        ImageFilter;

import 'package:flutter/foundation.dart'
    show
        kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:drayve/models/statistik.dart';
import 'package:drayve/data/statistikv2.dart';
import 'package:drayve/services/api_services.dart';
import 'package:drayve/pages/bio.dart';
import 'package:drayve/widgets/animated_background.dart';
import 'package:drayve/widgets/smooth_scroll.dart';
import 'package:drayve/widgets/custom_navbar.dart';

import 'latest_post.dart';
import 'discussion.dart';

class DriverDetailPage
    extends
        StatefulWidget {
  final Statistik driver;

  const DriverDetailPage({super.key, required this.driver});

  @override
  State<
    DriverDetailPage
  >
  createState() => _DriverDetailPageState();
}

class _DriverDetailPageState
    extends
        State<
          DriverDetailPage
        > {
  String _activeTab = 'Statistics';
  String? _hoveredTab;

  bool _isMobileMenuOpen = false;
  DriverSeasonStats? _liveSeasonStats;

  final SmoothScrollController _scrollController = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _fetchLiveDriverStats();
  }

  Future<
    void
  >
  _fetchLiveDriverStats() async {
    DriverStatistics? localStats;
    for (final s in statistikF1) {
      if (s.name.toLowerCase() ==
          widget.driver.nama.toLowerCase()) {
        localStats = s;
        break;
      }
    }
    if (localStats ==
        null)
      return;

    final live = await ApiService().getLiveDriverSeasonStats(
      widget.driver.nama,
      localStats.season2026,
    );
    if (mounted) {
      setState(() {
        _liveSeasonStats = live;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  LinearGradient _getTeamGradient(
    String teamName,
  ) {
    Color color1;
    Color color2;

    if (teamName.toLowerCase().contains(
      'ferrari',
    )) {
      color1 = const Color(
        0xFFE8002D,
      );
      color2 = const Color(
        0xFF7A0018,
      );
    } else if (teamName.toLowerCase().contains(
      'mercedes',
    )) {
      color1 = const Color(
        0xFF00A19B,
      );
      color2 = const Color(
        0xFF004D4A,
      );
    } else if (teamName.toLowerCase().contains(
      'mclaren',
    )) {
      color1 = const Color(
        0xFFFF8000,
      );
      color2 = const Color(
        0xFF804000,
      );
    } else if (teamName.toLowerCase().contains(
      'red bull',
    )) {
      color1 = const Color(
        0xFF152A72,
      );
      color2 = const Color(
        0xFF0A1539,
      );
    } else if (teamName.toLowerCase().contains(
      'aston',
    )) {
      color1 = const Color(
        0xFF229971,
      );
      color2 = const Color(
        0xFF0E4C38,
      );
    } else if (teamName.toLowerCase().contains(
      'williams',
    )) {
      color1 = const Color(
        0xFF005AFF,
      );
      color2 = const Color(
        0xFF002D80,
      );
    } else if (teamName.toLowerCase().contains(
      'audi',
    )) {
      color1 = const Color(
        0xFFE20514,
      );
      color2 = const Color(
        0xFF71020A,
      );
    } else if (teamName.toLowerCase().contains(
      'haas',
    )) {
      color1 = const Color(
        0xFFB6BABD,
      );
      color2 = const Color(
        0xFF5B5D5E,
      );
    } else if (teamName.toLowerCase().contains(
      'alpine',
    )) {
      color1 = const Color(
        0xFFFF90C3,
      );
      color2 = const Color(
        0xFF804861,
      );
    } else if (teamName.toLowerCase().contains(
      'racing bulls',
    )) {
      color1 = const Color(
        0xFF6692FF,
      );
      color2 = const Color(
        0xFF334980,
      );
    } else if (teamName.toLowerCase().contains(
      'cadillac',
    )) {
      color1 = const Color(
        0xFFD4A373,
      );
      color2 = const Color(
        0xFF6A5139,
      );
    } else {
      color1 = const Color(
        0xFF2A2D34,
      );
      color2 = const Color(
        0xFF000000,
      );
    }

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color1,
        color2,
      ],
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    bool isMobile =
        MediaQuery.of(
          context,
        ).size.width <
        800;

    List<
      String
    >
    nameParts = widget.driver.nama.split(
      ' ',
    );
    String firstName = nameParts.first;
    String lastName =
        nameParts.length >
            1
        ? nameParts
              .sublist(
                1,
              )
              .join(
                ' ',
              )
        : '';

    final bool useBottomNav =
        isMobile &&
        !kIsWeb;

    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: useBottomNav
          ? _buildBottomNav()
          : null,
      extendBody: useBottomNav,
      body: Stack(
        children: [
          const Positioned.fill(
            child: AnimatedBackground(),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================
              // TOP NAVBAR
              // ==========================================
              SafeArea(
                bottom: false,
                child: GlassNavbar(
                  margin: EdgeInsets.fromLTRB(
                    isMobile
                        ? 16
                        : 24,
                    8,
                    isMobile
                        ? 16
                        : 24,
                    8,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile
                        ? 18
                        : 28,
                    vertical: useBottomNav
                        ? 14
                        : (isMobile
                              ? 6
                              : 14),
                  ),
                  borderRadius: isMobile
                      ? 24
                      : 32,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(
                            context,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              Text(
                                'BACK',
                                style: GoogleFonts.montserrat(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (isMobile &&
                          !useBottomNav)
                        IconButton(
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
                        )
                      else if (!isMobile)
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _buildNavTab(
                                'Statistics',
                              ),
                              _buildNavTab(
                                'Biography',
                              ),
                              _buildNavTab(
                                'Latest Post',
                              ),
                              _buildNavTab(
                                'Discussion',
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ==========================================
              // SCROLLABLE CONTENT & MOBILE OVERLAY
              // ==========================================
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.only(
                        bottom: useBottomNav
                            ? 110.0
                            : 0.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // HERO SECTION
                          Container(
                            height: isMobile
                                ? 250
                                : 500,
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              gradient: _getTeamGradient(
                                widget.driver.tim,
                              ),
                            ),
                            child: Stack(
                              children: [
                                // Nomor Mobil Background
                                Positioned(
                                  right: isMobile
                                      ? -4
                                      : 50,
                                  top: isMobile
                                      ? 8
                                      : null, // <--- TAMBAHKAN INI: Di mobile posisinya nempel atas
                                  bottom: isMobile
                                      ? null
                                      : -20, // <--- UBAH INI: Di mobile bottom-nya dinonaktifkan (null)
                                  child:
                                      Text(
                                        widget.driver.nomorMobil.toString(),
                                        style: GoogleFonts.montserrat(
                                          // Ukuran font diperkecil sedikit di mobile agar pas di pojok atas
                                          fontSize: isMobile
                                              ? 115
                                              : 450,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black.withValues(
                                            alpha: 0.12,
                                          ),
                                          height: 1.0,
                                        ),
                                      ).animate().fade(
                                        duration: 750.ms,
                                        curve: Curves.easeOut,
                                      ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: isMobile
                                        ? 20
                                        : 40,
                                    left: isMobile
                                        ? 24
                                        : 80,
                                    right: isMobile
                                        ? 24
                                        : 80,
                                  ),
                                  child: isMobile
                                      ? _buildMobileHero(
                                          firstName,
                                          lastName,
                                        )
                                      : _buildDesktopHero(
                                          firstName,
                                          lastName,
                                        ),
                                ),
                              ],
                            ),
                          ),

                          AnimatedSwitcher(
                            duration: const Duration(
                              milliseconds: 320,
                            ),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: Container(
                              key:
                                  ValueKey<
                                    String
                                  >(
                                    _activeTab,
                                  ),
                              child: _buildTabContent(
                                isMobile,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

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

                    if (isMobile &&
                        !useBottomNav)
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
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
                                    ? 270.0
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
                                        'Statistics',
                                        Icons.analytics_outlined,
                                      ),
                                      _buildDropdownItem(
                                        'Biography',
                                        Icons.menu_book_rounded,
                                      ),
                                      _buildDropdownItem(
                                        'Latest Post',
                                        Icons.feed_outlined,
                                      ),
                                      _buildDropdownItem(
                                        'Discussion',
                                        Icons.forum_outlined,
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
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    const items =
        <
          (
            String,
            IconData,
            IconData,
          )
        >[
          (
            'Statistics',
            Icons.analytics_outlined,
            Icons.analytics,
          ),
          (
            'Biography',
            Icons.menu_book_outlined,
            Icons.menu_book_rounded,
          ),
          (
            'Latest Post',
            Icons.feed_outlined,
            Icons.feed,
          ),
          (
            'Discussion',
            Icons.forum_outlined,
            Icons.forum,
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
    String title,
    IconData icon,
    IconData selectedIcon,
  ) {
    final bool isSelected =
        _activeTab ==
        title;
    final color = isSelected
        ? const Color(
            0xFFE8002D,
          )
        : Colors.white70;
    return InkWell(
      onTap: () {
        if (_activeTab !=
            title) {
          setState(
            () => _activeTab = title,
          );
        }
      },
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
              title,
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

  Widget _buildDropdownItem(
    String title,
    IconData icon,
  ) {
    final bool isSelected =
        _activeTab ==
        title;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _isMobileMenuOpen = false;
          });
          Future.delayed(
            const Duration(
              milliseconds: 150,
            ),
            () {
              setState(() {
                _activeTab = title;
              });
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
                title,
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

  Widget _buildNavTab(
    String title,
  ) {
    final bool isActive =
        _activeTab ==
        title;
    final bool isHovered =
        _hoveredTab ==
        title;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter:
          (
            _,
          ) => setState(
            () => _hoveredTab = title,
          ),
      onExit:
          (
            _,
          ) => setState(
            () => _hoveredTab = null,
          ),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = title;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(
                  milliseconds: 180,
                ),
                style: GoogleFonts.montserrat(
                  color:
                      isActive ||
                          isHovered
                      ? Colors.white
                      : Colors.white54,
                  fontSize: 14,
                  fontWeight: isActive
                      ? FontWeight.bold
                      : FontWeight.w500,
                ),
                child: Text(
                  title,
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
                width: isActive
                    ? 44
                    : (isHovered
                          ? 24
                          : 0),
                decoration: BoxDecoration(
                  color: isActive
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
      ),
    );
  }

  Widget _buildTabContent(
    bool isMobile,
  ) {
    if (_activeTab ==
        'Biography') {
      return BioTab(
        driverName: widget.driver.nama,
        isMobile: isMobile,
      );
    } else if (_activeTab ==
        'Latest Post') {
      return LatestPostTab(
        driverName: widget.driver.nama,
        driverTeam: widget.driver.tim,
        fotoAset: widget.driver.fotoAset,
        isMobile: isMobile,
        onOpenDiscussion: () => setState(() => _activeTab = 'Discussion'),
      );
    } else if (_activeTab ==
        'Discussion') {
      return DiscussionTab(
        driverName: widget.driver.nama,
        isMobile: isMobile,
      );
    }

    DriverStatistics? detailStats;
    try {
      detailStats = statistikF1.firstWhere(
        (
          stats,
        ) =>
            stats.name.toLowerCase() ==
            widget.driver.nama.toLowerCase(),
      );
    } catch (
      e
    ) {
      detailStats = null;
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 24.0
            : 80.0,
        vertical: 40.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detailStats ==
              null)
            Center(
              child: Text(
                "Detailed statistics not available for this driver.",
                style: GoogleFonts.montserrat(
                  color: Colors.white54,
                ),
              ),
            )
          else ...[
            Text(
              "STATISTICS",
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: isMobile
                    ? 32
                    : 48,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              "2026 SEASON",
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: isMobile
                    ? 20
                    : 28,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(
              height: 32,
            ),
            Container(
              height: 280,
              padding: const EdgeInsets.all(
                24,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.03,
                ),
                borderRadius: BorderRadius.circular(
                  20,
                ),
                border: Border.all(
                  color: Colors.white12,
                ),
              ),
              child: _F1RadarChart(
                stats:
                    _liveSeasonStats ??
                    detailStats.season2026,
                themeColor: _getTeamGradient(
                  widget.driver.tim,
                ).colors.first,
              ),
            ),
            const SizedBox(
              height: 48,
            ),
            isMobile
                ? Column(
                    children: [
                      _buildSeasonStatsColumn(
                        detailStats,
                      ),
                      const SizedBox(
                        height: 60,
                      ),
                      _buildCareerStatsColumn(
                        detailStats,
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: _buildSeasonStatsColumn(
                          detailStats,
                        ),
                      ),
                      const SizedBox(
                        width: 80,
                      ),
                      Expanded(
                        flex: 1,
                        child: _buildCareerStatsColumn(
                          detailStats,
                        ),
                      ),
                    ],
                  ),
          ],
          const SizedBox(
            height: 80,
          ),
        ],
      ),
    );
  }

  Widget _buildSeasonStatsColumn(
    DriverStatistics stats,
  ) {
    final season =
        _liveSeasonStats ??
        stats.season2026;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Season Position",
                _formatPosition(
                  season.seasonPosition,
                ),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Season Points",
                season.seasonPoints.toString(),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(
            vertical: 24.0,
          ),
          child: Divider(
            color: Colors.white24,
            height: 1,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Grand Prix Races",
                season.grandPrixRaces.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Grand Prix Points",
                season.grandPrixPoints.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 24,
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Grand Prix Wins",
                season.grandPrixWins.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Grand Prix Podiums",
                season.grandPrixPodiums.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 24,
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Grand Prix Poles",
                season.grandPrixPoles.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Grand Prix Top 10s",
                season.grandPrixTop10s.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 24,
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "DHL Fastest Laps",
                season.fastestLaps.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "DNFs",
                season.dnfs.toString(),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(
            vertical: 24.0,
          ),
          child: Divider(
            color: Colors.white24,
            height: 1,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Sprint Races",
                season.sprintRaces.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Sprint Points",
                season.sprintPoints.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 24,
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Sprint Wins",
                season.sprintWins.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Sprint Podiums",
                season.sprintPodiums.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 24,
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatRow(
                "Sprint Poles",
                season.sprintPoles.toString(),
              ),
            ),
            const SizedBox(
              width: 24,
            ),
            Expanded(
              child: _buildStatRow(
                "Sprint Top 10s",
                season.sprintTop10s.toString(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCareerStatsColumn(
    DriverStatistics stats,
  ) {
    return Container(
      padding: const EdgeInsets.all(
        32,
      ),
      decoration: BoxDecoration(
        color:
            const Color(
              0xFF15151E,
            ).withOpacity(
              0.9,
            ),
        borderRadius: BorderRadius.circular(
          16,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "CAREER STATS",
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(
            height: 32,
          ),
          _buildCareerRow(
            "Grands Prix Entered",
            stats.career.grandsPrixEntered.toString(),
          ),
          _buildCareerRow(
            "Career Points",
            _formatCareerPoints(
              stats.career.careerPoints,
            ),
          ),
          _buildCareerRow(
            "Highest Race Finish",
            "${stats.career.highestRaceFinish} (x${stats.career.highestRaceFinishCount})",
          ),
          _buildCareerRow(
            "Podiums",
            stats.career.podiums.toString(),
          ),
          _buildCareerRow(
            "Highest Grid Position",
            "${stats.career.highestGridPosition} (x${stats.career.highestGridPositionCount})",
          ),
          _buildCareerRow(
            "Pole Positions",
            stats.career.polePositions.toString(),
          ),
          _buildCareerRow(
            "World Championships",
            stats.career.worldChampionships.toString(),
          ),
          _buildCareerRow(
            "DNFs",
            stats.career.dnfs.toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    String label,
    String value,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        const SizedBox(
          height: 4,
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCareerRow(
    String label,
    String value,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.montserrat(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(
              width: 12,
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(
            vertical: 16.0,
          ),
          child: Divider(
            color: Colors.white12,
            height: 1,
          ),
        ),
      ],
    );
  }

  String _formatPosition(
    int pos,
  ) {
    if (pos ==
        0)
      return "-";
    if (pos ==
        1)
      return "1st";
    if (pos ==
        2)
      return "2nd";
    if (pos ==
        3)
      return "3rd";
    return "${pos}th";
  }

  String _formatCareerPoints(
    double points,
  ) {
    if (points ==
        points.roundToDouble()) {
      return points.toInt().toString();
    }
    return points.toString();
  }

  // --- LAYOUT DESKTOP ---
  Widget _buildDesktopHero(
    String firstName,
    String lastName,
  ) {
    final double w = MediaQuery.of(
      context,
    ).size.width;
    final double h = 500.0; // Sesuai dengan tinggi container di build()

    return SizedBox(
      width: double.infinity,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // --- 1. MOBIL (Di Belakang Pembalap) ---
          Positioned(
            left:
                w *
                -0.10, // Geser mobil ke arah kanan agar tidak menabrak teks
            bottom:
                h *
                0.10, // Ketinggian mobil dari lantai
            width:
                w *
                0.70, // Lebar mobil proporsional dengan layar
            child:
                Image.asset(
                      widget.driver.fotoMobil,
                      fit: BoxFit.contain,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) => const SizedBox(),
                    )
                    .animate(
                      delay: 350.ms,
                    )
                    .fade(
                      duration: 300.ms,
                      curve: Curves.easeOut,
                    )
                    .slideX(
                      begin: -1.5,
                      end: 0,
                      duration: 650.ms,
                      curve: Curves.easeOutCubic,
                    ),
          ),

          // --- 2. PEMBALAP (DEAD CENTER & EFEK TERPOTONG) ---
          Positioned(
            left: 0,
            right: 0, // Kunci kiri dan kanan = DEAD CENTER secara horizontal
            bottom:
                -h *
                0.90, // Dorong ke bawah 55% agar kaki terpotong
            height:
                h *
                1.9, // Besarkan 155% agar kepala tetap pas di atas
            child:
                Transform.rotate(
                      angle: 0.0,
                      child: Image.asset(
                        widget.driver.fotoAset,
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter, // Jangkar fokus di kepala
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) => const SizedBox(),
                      ),
                    )
                    .animate()
                    .fade(
                      duration: 600.ms,
                      curve: Curves.easeOut,
                    )
                    .slideY(
                      begin: 0.4,
                      end: 0,
                      duration: 900.ms,
                      curve: Curves.easeOutBack,
                    ),
          ),

          // --- 3. TEKS (Tetap di Kiri Bawah) ---
          Positioned(
            left: 0,
            bottom: 80,
            child:
                Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          firstName,
                          style: GoogleFonts.caveat(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 10.0,
                                offset: Offset(
                                  2.0,
                                  2.0,
                                ),
                              ),
                              Shadow(
                                color: Colors.black,
                                blurRadius: 25.0,
                              ),
                              Shadow(
                                color: Colors.black,
                                blurRadius: 40.0,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          lastName.toUpperCase(),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 72,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 10.0,
                                offset: Offset(
                                  3.0,
                                  3.0,
                                ),
                              ),
                              Shadow(
                                color: Colors.black,
                                blurRadius: 30.0,
                              ),
                              Shadow(
                                color: Colors.black,
                                blurRadius: 50.0,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 24,
                        ),
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: 0.9,
                                    ),
                                    blurRadius: 10.0,
                                    spreadRadius: 2.0,
                                    offset: const Offset(
                                      2.0,
                                      2.0,
                                    ),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/flags/${widget.driver.negara}.webp',
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (
                                      context,
                                      error,
                                      stackTrace,
                                    ) => const Icon(
                                      Icons.flag,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                              ),
                            ),
                            const SizedBox(
                              width: 12,
                            ),
                            Text(
                              "${widget.driver.negara[0].toUpperCase()}${widget.driver.negara.substring(1)}  |  ${widget.driver.tim}  |  ${widget.driver.nomorMobil}",
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 8.0,
                                    offset: Offset(
                                      2.0,
                                      2.0,
                                    ),
                                  ),
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 20.0,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                    .animate(
                      delay: 200.ms,
                    )
                    .fade(
                      duration: 450.ms,
                      curve: Curves.easeOut,
                    )
                    .slideY(
                      begin: 0.15,
                      end: 0,
                      duration: 750.ms,
                      curve: Curves.easeOutCubic,
                    ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LAYOUT MOBILE (DEAD CENTER & POTONG KAKI RESPONSIVE)
  // ==========================================
  Widget _buildMobileHero(
    String firstName,
    String lastName,
  ) {
    final double w = MediaQuery.of(
      context,
    ).size.width;
    final double h = 250.0; // Sesuai dengan tinggi container di build()

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // --- 1. MOBIL DI BELAKANG ---
        Positioned(
          bottom: 0,
          right: -24, // Melebar melebihi padding
          left: -24,
          child: SizedBox(
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left:
                      -w *
                      0.05,
                  right:
                      -w *
                      0.05,
                  bottom: 6,
                  child:
                      Transform.rotate(
                            angle: -0.0,
                            child: Image.asset(
                              widget.driver.fotoMobil,
                              fit: BoxFit.contain,
                              cacheWidth: 720,
                              errorBuilder: (
                                context,
                                error,
                                stackTrace,
                              ) => const SizedBox(),
                            ),
                          )
                          .animate(
                            delay: 350.ms,
                          )
                          .fade(
                            duration: 300.ms,
                            curve: Curves.easeOut,
                          )
                          .slideX(
                            begin: -1.5,
                            end: 0,
                            duration: 650.ms,
                            curve: Curves.easeOutCubic,
                          ),
                ),
              ],
            ),
          ),
        ),

        // --- 2. TEKS (DI ATAS MOBIL, DI BELAKANG PEMBALAP) ---
        SizedBox(
          width: double.infinity,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width:
                  w *
                  0.33,
              child:
                  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            firstName,
                            style: GoogleFonts.caveat(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w400,
                              height: 1.0,
                              shadows: const [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 8.0,
                                  offset: Offset(
                                    1.0,
                                    1.0,
                                  ),
                                ),
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 20.0,
                                ),
                              ],
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              lastName.toUpperCase(),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 10.0,
                                    offset: Offset(
                                      2.0,
                                      2.0,
                                    ),
                                  ),
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 25.0,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.9,
                                      ),
                                      blurRadius: 8.0,
                                      spreadRadius: 1.0,
                                      offset: const Offset(
                                        1.0,
                                        1.0,
                                      ),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/flags/${widget.driver.negara}.webp',
                                  fit: BoxFit.cover,
                                  cacheWidth: 96,
                                  errorBuilder: (
                                    context,
                                    error,
                                    stackTrace,
                                  ) => const SizedBox(),
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              Flexible(
                                child: Text(
                                  "${widget.driver.negara[0].toUpperCase()}${widget.driver.negara.substring(1)} | ${widget.driver.tim}",
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black,
                                        blurRadius: 5.0,
                                        offset: Offset(
                                          1.0,
                                          1.0,
                                        ),
                                      ),
                                      Shadow(
                                        color: Colors.black,
                                        blurRadius: 15.0,
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                      .animate(
                        delay: 200.ms,
                      )
                      .fade(
                        duration: 450.ms,
                        curve: Curves.easeOut,
                      )
                      .slideY(
                        begin: 0.15,
                        end: 0,
                        duration: 750.ms,
                        curve: Curves.easeOutCubic,
                      ),
            ),
          ),
        ),

        // --- 3. PEMBALAP DEAD CENTER (DI ATAS TULISAN) ---
        Positioned(
          bottom: 0,
          right: -24,
          left: -24,
          child: IgnorePointer(
            child: SizedBox(
              height: h,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom:
                        -h *
                        0.65,
                    height:
                        h *
                        1.60,
                    child:
                        Image.asset(
                              widget.driver.fotoAset,
                              fit: BoxFit.contain,
                              alignment: Alignment.topCenter,
                              cacheHeight: 900,
                              errorBuilder: (
                                context,
                                error,
                                stackTrace,
                              ) => const SizedBox(),
                            )
                            .animate()
                            .fade(
                              duration: 600.ms,
                              curve: Curves.easeOut,
                            )
                            .slideY(
                              begin: 0.4,
                              end: 0,
                              duration: 900.ms,
                              curve: Curves.easeOutBack,
                            ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _F1RadarChart
    extends
        StatelessWidget {
  final DriverSeasonStats stats;
  final Color themeColor;

  const _F1RadarChart({required this.stats, required this.themeColor});

  @override
  Widget build(
    BuildContext context,
  ) {
    final consistency =
        (stats.grandPrixRaces -
                stats.dnfs)
            .toDouble();

    return RadarChart(
      RadarChartData(
        dataSets: [
          RadarDataSet(
            fillColor: themeColor.withValues(
              alpha: 0.25,
            ),
            borderColor: themeColor,
            entryRadius: 4,
            dataEntries: [
              RadarEntry(
                value: stats.grandPrixWins.toDouble(),
              ),
              RadarEntry(
                value: stats.grandPrixPodiums.toDouble(),
              ),
              RadarEntry(
                value: stats.grandPrixTop10s.toDouble(),
              ),
              RadarEntry(
                value: consistency,
              ),
              RadarEntry(
                value: stats.grandPrixPoles.toDouble(),
              ),
            ],
            borderWidth: 2.5,
          ),
        ],
        radarBackgroundColor: Colors.transparent,
        borderData: FlBorderData(
          show: false,
        ),
        radarBorderData: const BorderSide(
          color: Colors.white12,
          width: 1.5,
        ),
        titlePositionPercentageOffset: 0.15,
        titleTextStyle: GoogleFonts.montserrat(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        getTitle:
            (
              index,
              angle,
            ) {
              switch (index) {
                case 0:
                  return const RadarChartTitle(
                    text: 'Wins',
                  );
                case 1:
                  return const RadarChartTitle(
                    text: 'Podiums',
                  );
                case 2:
                  return const RadarChartTitle(
                    text: 'Top 10s',
                  );
                case 3:
                  return const RadarChartTitle(
                    text: 'Consistency',
                  );
                case 4:
                  return const RadarChartTitle(
                    text: 'Poles',
                  );
                default:
                  return const RadarChartTitle(
                    text: '',
                  );
              }
            },
        tickCount: 5,
        ticksTextStyle: const TextStyle(
          color: Colors.transparent,
        ),
        tickBorderData: const BorderSide(
          color: Colors.white12,
        ),
        gridBorderData: const BorderSide(
          color: Colors.white24,
          width: 1.5,
        ),
      ),
      duration: const Duration(
        milliseconds: 600,
      ),
      curve: Curves.easeOutCubic,
    );
  }
}
