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
                            'Starred Strategies',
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
                padding: const EdgeInsets.only(top: 35, left: 52, right: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 28,
                    children: [
                        Container(
                            padding: const EdgeInsets.only(top: 8, right: 14, bottom: 8),
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                spacing: 8,
                                children: [
                                    Container(
                                        width: 25,
                                        height: 25,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Stack(),
                                    ),
                                    Text(
                                        'Back to Profile',
                                        style: TextStyle(
                                            color: const Color(0xFF802521),
                                            fontSize: 22,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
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
                                spacing: 7,
                                children: [
                                    Text(
                                        'Saved Clears',
                                        style: TextStyle(
                                            color: const Color(0xFF181818),
                                            fontSize: 39,
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w700,
                                        ),
                                    ),
                                    Text(
                                        'Strategies you’ve starred for another run.',
                                        style: TextStyle(
                                            color: const Color(0xFF423F37),
                                            fontSize: 24,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w400,
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                    Text(
                                        'RECENT STARS',
                                        style: TextStyle(
                                            color: const Color(0xFF802521),
                                            fontSize: 19,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.10,
                                        ),
                                    ),
                                    Text(
                                        'Recently starred',
                                        style: TextStyle(
                                            color: const Color(0xFF423F37),
                                            fontSize: 20,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w400,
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
                                spacing: 19,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        height: 162,
                                        padding: const EdgeInsets.only(right: 16),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 18,
                                            children: [
                                                Container(
                                                    width: 229,
                                                    height: 162,
                                                    decoration: BoxDecoration(
                                                        image: DecorationImage(
                                                            image: NetworkImage("https://placehold.co/229x162"),
                                                            fit: BoxFit.fill,
                                                        ),
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 8,
                                                            children: [
                                                                SizedBox(
                                                                    width: 414,
                                                                    child: Text(
                                                                        'EA-EX-8 · Low-Rarity Relay',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 25,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Text(
                                                                    'EA-EX-8  ·  MossTactics',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 20,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFD9A441),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'Low Rarity',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 18,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: BoxDecoration(),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                                    spacing: 6,
                                                                                    children: [
                                                                                        Container(
                                                                                            width: 24,
                                                                                            height: 24,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Text(
                                                                                            '6',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 20,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w400,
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
                                                ),
                                                Container(
                                                    width: 25,
                                                    height: 25,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Stack(),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 162,
                                        padding: const EdgeInsets.only(right: 16),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 18,
                                            children: [
                                                Container(
                                                    width: 229,
                                                    height: 162,
                                                    decoration: BoxDecoration(
                                                        image: DecorationImage(
                                                            image: NetworkImage("https://placehold.co/229x162"),
                                                            fit: BoxFit.fill,
                                                        ),
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 8,
                                                            children: [
                                                                SizedBox(
                                                                    width: 414,
                                                                    child: Text(
                                                                        '1-7 · Starter Squad Only',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 25,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Text(
                                                                    '1-7  ·  LapplandMain',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 20,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFD9A441),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'Starter Squad',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 18,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: BoxDecoration(),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                                    spacing: 6,
                                                                                    children: [
                                                                                        Container(
                                                                                            width: 24,
                                                                                            height: 24,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Text(
                                                                                            '42',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 20,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w400,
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
                                                ),
                                                Container(
                                                    width: 25,
                                                    height: 25,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Stack(),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 162,
                                        padding: const EdgeInsets.only(right: 16),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 18,
                                            children: [
                                                Container(
                                                    width: 229,
                                                    height: 162,
                                                    decoration: BoxDecoration(
                                                        image: DecorationImage(
                                                            image: NetworkImage("https://placehold.co/229x162"),
                                                            fit: BoxFit.fill,
                                                        ),
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 8,
                                                            children: [
                                                                SizedBox(
                                                                    width: 414,
                                                                    child: Text(
                                                                        'Masses’ Travels · Route Notes',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 25,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Text(
                                                                    'EA-8  ·  MossTactics',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 20,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFD9A441),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'No Retreat',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 18,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: BoxDecoration(),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                                    spacing: 6,
                                                                                    children: [
                                                                                        Container(
                                                                                            width: 24,
                                                                                            height: 24,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Text(
                                                                                            '58',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 20,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w400,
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
                                                ),
                                                Container(
                                                    width: 25,
                                                    height: 25,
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
                                            top: 89,
                                            child: Text(
                                                'Search',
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
                                            top: 85,
                                            child: Text(
                                                'Profile',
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
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Starred Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Back to Profile',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Saved Clears',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 39,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Strategies you’ve starred for another run.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'RECENT STARS',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.10,
    ),
)
// ---
Text(
    'Recently starred',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'EA-EX-8 · Low-Rarity Relay',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'EA-EX-8  ·  MossTactics',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Low Rarity',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '6',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1-7 · Starter Squad Only',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1-7  ·  LapplandMain',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Starter Squad',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '42',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Masses’ Travels · Route Notes',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'EA-8  ·  MossTactics',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'No Retreat',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '58',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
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
        color: const Color(0xFF181818),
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
        color: const Color(0xFFF5EDDD),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)