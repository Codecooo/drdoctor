// shown when clicking randomizer on home screen who then show this popup

Container(
    width: 824,
    height: 1834,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0x99181511)),
    child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            Container(
                width: 736,
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                    color: const Color(0xFFF5EDDD),
                    shape: RoundedRectangleBorder(
                        side: BorderSide(
                            width: 2,
                            color: const Color(0xFFBA8530),
                        ),
                    ),
                ),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Container(
                            width: double.infinity,
                            height: 94,
                            padding: const EdgeInsets.only(left: 24, right: 22),
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                spacing: 12,
                                children: [
                                    Container(
                                        width: 46.80,
                                        height: 49,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Stack(),
                                    ),
                                    SizedBox(
                                        width: 559.20,
                                        child: Text(
                                            'Randomizer',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 39,
                                                fontFamily: 'Outfit',
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                    ),
                                    Container(
                                        width: 56,
                                        height: 56,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFFF5EDDD),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 2,
                                                    color: const Color(0xFFB3643B),
                                                ),
                                                borderRadius: BorderRadius.circular(8),
                                            ),
                                        ),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Container(
                                                    width: 26,
                                                    height: 26,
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
                            padding: const EdgeInsets.only(
                                top: 23,
                                left: 24,
                                right: 24,
                                bottom: 26,
                            ),
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 24,
                                children: [
                                    SizedBox(
                                        width: 684,
                                        child: Text(
                                            'Pick a stage or leave it on Any. Each roll draws one tag from your pool.',
                                            style: TextStyle(
                                                color: const Color(0xFF423F37),
                                                fontSize: 24,
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
                                            ),
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 16,
                                            children: [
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
                                                                Text(
                                                                    'Stage',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 28,
                                                                        fontFamily: 'Outfit',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    height: 66,
                                                                    padding: const EdgeInsets.only(left: 16, right: 14),
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: ShapeDecoration(
                                                                        shape: RoundedRectangleBorder(
                                                                            side: BorderSide(
                                                                                width: 4,
                                                                                color: const Color(0xFFB3643B),
                                                                            ),
                                                                            borderRadius: BorderRadius.circular(8),
                                                                        ),
                                                                    ),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                            Text(
                                                                                'Any stage',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF181818),
                                                                                    fontSize: 23,
                                                                                    fontFamily: 'Inter',
                                                                                    fontWeight: FontWeight.w400,
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                width: 26,
                                                                                height: 26,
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
                                                ),
                                                Container(
                                                    width: 276,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 8,
                                                        children: [
                                                            Text(
                                                                'Squad size',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 28,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                height: 66,
                                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 4,
                                                                            color: const Color(0xFFB3643B),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(8),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                        Container(
                                                                            width: 44,
                                                                            height: 44,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFEBE1CE),
                                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 26,
                                                                                        height: 26,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            '6 operators',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 23,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 44,
                                                                            height: 44,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFEBE1CE),
                                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 26,
                                                                                        height: 26,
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
                                            spacing: 8,
                                            children: [
                                                Text(
                                                    'Tag pool',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 28,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Text(
                                                    'One of the selected tags will become your rule.',
                                                    style: TextStyle(
                                                        color: const Color(0xFF423F37),
                                                        fontSize: 21,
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
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 10,
                                                        children: [
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFD9A441),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'No Retreat',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFD9A441),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'No Hit',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 1.50,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Text(
                                                                            'Melee Only',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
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
                                            spacing: 8,
                                            children: [
                                                Text(
                                                    'Allowed rarities',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 28,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Text(
                                                    'Only operators of these rarities can join your squad.',
                                                    style: TextStyle(
                                                        color: const Color(0xFF423F37),
                                                        fontSize: 21,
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
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 10,
                                                        children: [
                                                            Container(
                                                                width: 126,
                                                                height: 54,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 1.50,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Text(
                                                                            '6★',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 126,
                                                                height: 54,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFE0E6D3),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFF5C7F70),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            '5★',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 126,
                                                                height: 54,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFE0E6D3),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFF5C7F70),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            '4★',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 126,
                                                                height: 54,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFE0E6D3),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFF5C7F70),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            '3★',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 126,
                                                                height: 54,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 1.50,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(7),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 7,
                                                                    children: [
                                                                        Text(
                                                                            '1★',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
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
                                            spacing: 8,
                                            children: [
                                                Text(
                                                    'Allowed classes',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 28,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Text(
                                                    'Only checked classes can appear in the rolled squad.',
                                                    style: TextStyle(
                                                        color: const Color(0xFF423F37),
                                                        fontSize: 21,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w400,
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
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    spacing: 10,
                                                                    children: [
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFE0E6D3),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 2,
                                                                                        color: const Color(0xFF5C7F70),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 20,
                                                                                        height: 20,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                    Text(
                                                                                        'Guard',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFE0E6D3),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 2,
                                                                                        color: const Color(0xFF5C7F70),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 20,
                                                                                        height: 20,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                    Text(
                                                                                        'Defender',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFE0E6D3),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 2,
                                                                                        color: const Color(0xFF5C7F70),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 20,
                                                                                        height: 20,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                    Text(
                                                                                        'Sniper',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFE0E6D3),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 2,
                                                                                        color: const Color(0xFF5C7F70),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 20,
                                                                                        height: 20,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                    Text(
                                                                                        'Medic',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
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
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    spacing: 10,
                                                                    children: [
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFF5EDDD),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 1.50,
                                                                                        color: const Color(0xFFBA8530),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Text(
                                                                                        'Supporter',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFF5EDDD),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 1.50,
                                                                                        color: const Color(0xFFBA8530),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Text(
                                                                                        'Specialist',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 163.50,
                                                                            height: 54,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFE0E6D3),
                                                                                shape: RoundedRectangleBorder(
                                                                                    side: BorderSide(
                                                                                        width: 2,
                                                                                        color: const Color(0xFF5C7F70),
                                                                                    ),
                                                                                    borderRadius: BorderRadius.circular(7),
                                                                                ),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                spacing: 7,
                                                                                children: [
                                                                                    Container(
                                                                                        width: 20,
                                                                                        height: 20,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(),
                                                                                        child: Stack(),
                                                                                    ),
                                                                                    Text(
                                                                                        'Caster',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 22,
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
                                            spacing: 8,
                                            children: [
                                                Text(
                                                    'Exclude operators',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 28,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 10,
                                                        children: [
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 12,
                                                                    left: 14,
                                                                    right: 13,
                                                                    bottom: 12,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            'Myrtle',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 3,
                                                                            color: const Color(0xFFB3643B),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(8),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Container(
                                                                            width: 22,
                                                                            height: 22,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'Add operator',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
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
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(
                                top: 19,
                                left: 24,
                                right: 24,
                                bottom: 20,
                            ),
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 14,
                                children: [
                                    Container(
                                        width: 182,
                                        height: 72,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFFF5EDDD),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 3,
                                                    color: const Color(0xFFB3643B),
                                                ),
                                                borderRadius: BorderRadius.circular(8),
                                            ),
                                        ),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Text(
                                                    'Cancel',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 27,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: 484,
                                        height: 72,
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
                                                    'Generate challenge',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 27,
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
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Randomizer',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 39,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Pick a stage or leave it on Any. Each roll draws one tag from your pool.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Stage',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Any stage',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Squad size',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '6 operators',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Tag pool',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'One of the selected tags will become your rule.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'No Retreat',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'No Hit',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Melee Only',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Allowed rarities',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Only operators of these rarities can join your squad.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '6★',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '5★',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '4★',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '3★',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1★',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Allowed classes',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Only checked classes can appear in the rolled squad.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Guard',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Defender',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Sniper',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Medic',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Supporter',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Specialist',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Caster',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Exclude operators',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Myrtle',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Add operator',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Cancel',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 27,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Generate challenge',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 27,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)