Container(
    width: 824,
    height: 1834,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0xFFF5EDDD)),
    child: Stack(
        children: [
            Container(
                width: double.infinity,
                height: 114,
                padding: const EdgeInsets.only(top: 35, left: 52),
                child: Stack(
                    children: [
                        Text(
                            'Search',
                            style: TextStyle(
                                color: const Color(0xFF181818),
                                fontSize: 42,
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w700,
                            ),
                        ),
                        Positioned(
                            left: 52,
                            top: 88,
                            child: Container(
                                width: 252,
                                height: 4,
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF802521)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 1560,
                padding: const EdgeInsets.only(top: 49, left: 52, right: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 34,
                    children: [
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                    Text(
                                        'Find a Strategy',
                                        style: TextStyle(
                                            color: const Color(0xFF181818),
                                            fontSize: 43,
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w700,
                                        ),
                                    ),
                                    SizedBox(
                                        width: 469,
                                        child: Text(
                                            'Search community strategies by title ,\ntag, or operator.',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 24,
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
                                            ),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 28,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 10,
                                            children: [
                                                Text(
                                                    'Strategy title',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 26,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 82,
                                                    padding: const EdgeInsets.only(left: 30, right: 29),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 16,
                                                        children: [
                                                            Text(
                                                                'Enter a strategy title',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF7A766E),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 27,
                                                                height: 45,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 10,
                                            children: [
                                                Text(
                                                    'Tags',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 26,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 82,
                                                    padding: const EdgeInsets.only(left: 30, right: 29),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 16,
                                                        children: [
                                                            Text(
                                                                'Any tags',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 28,
                                                                height: 22,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 10,
                                            children: [
                                                Text(
                                                    'Operators included',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 26,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 82,
                                                    padding: const EdgeInsets.only(left: 30, right: 29),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 16,
                                                        children: [
                                                            Text(
                                                                'Any operators',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 28,
                                                                height: 22,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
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
                        Container(
                            width: double.infinity,
                            height: 74,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFF5C7F70),
                                shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 2,
                                        color: const Color(0xFFBA8530),
                                    ),
                                ),
                            ),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                    Text(
                                        'Search strategies',
                                        style: TextStyle(
                                            color: const Color(0xFF181818),
                                            fontSize: 28,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                child: Stack(
                    children: [
                        Positioned(
                            left: 8,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 41,
                                            top: 13,
                                            child: Container(
                                                width: 56,
                                                height: 62,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 35.50,
                                            top: 84,
                                            child: Text(
                                                'Home',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 176,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 31,
                                            top: 7,
                                            child: Container(
                                                width: 76,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 26,
                                            top: 89,
                                            child: Text(
                                                'Planner',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 343,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 8,
                                            top: 0,
                                            child: Container(
                                                width: 122,
                                                height: 130,
                                                decoration: ShapeDecoration(
                                                    color: const Color(0xFFB3643B),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                            ),
                                        ),
                                        Positioned(
                                            left: 49,
                                            top: 10,
                                            child: Container(
                                                width: 40,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 29.50,
                                            top: 85,
                                            child: Text(
                                                'Search',
                                                style: TextStyle(
                                                    color: const Color(0xFFF5EDDD),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 506,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 34,
                                            top: 10,
                                            child: Container(
                                                width: 70,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 11,
                                            top: 90,
                                            child: Text(
                                                'Strategies',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 668,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 49.50,
                                            top: 9,
                                            child: Container(
                                                width: 39,
                                                height: 76,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 32.50,
                                            top: 90,
                                            child: Text(
                                                'Profile',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Search',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Find a Strategy',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 43,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Search community strategies by title ,\ntag, or operator.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategy title',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Enter a strategy title',
    style: TextStyle(
        color: const Color(0xFF7A766E),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Tags',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Any tags',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Operators included',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Any operators',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Search strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Home',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Planner',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Search',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Profile',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)