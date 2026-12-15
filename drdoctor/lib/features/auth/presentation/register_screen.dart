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
                            'DrDoctor',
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
                height: 1720,
                padding: const EdgeInsets.only(top: 34, left: 52, right: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 29,
                    children: [
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFFEBE1CE),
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
                                        height: 60,
                                        padding: const EdgeInsets.symmetric(horizontal: 24),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Text(
                                                    'DOCTOR CHECKPOINT',
                                                    style: TextStyle(
                                                        color: const Color(0xFFF5EDDD),
                                                        fontSize: 21,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.25,
                                                    ),
                                                ),
                                                Text(
                                                    '02 / INTAKE',
                                                    style: TextStyle(
                                                        color: const Color(0xFFF5EDDD),
                                                        fontSize: 19,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 326,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Expanded(
                                                    child: Container(
                                                        height: double.infinity,
                                                        padding: const EdgeInsets.only(left: 24, right: 15),
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 12,
                                                            children: [
                                                                Text(
                                                                    'RECRUIT BRIEFING',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF802521),
                                                                        fontSize: 18,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w700,
                                                                        letterSpacing: 1.65,
                                                                    ),
                                                                ),
                                                                SizedBox(
                                                                    width: 677,
                                                                    child: Text(
                                                                        'Ready to\nreport in?',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 57,
                                                                            fontFamily: 'Outfit',
                                                                            fontWeight: FontWeight.w700,
                                                                            height: 1.04,
                                                                        ),
                                                                    ),
                                                                ),
                                                                SizedBox(
                                                                    width: 677,
                                                                    child: Text(
                                                                        'Pick a codename and share your first Arknights clear.',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF423F37),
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
                                    Container(
                                        width: double.infinity,
                                        height: 45,
                                        padding: const EdgeInsets.symmetric(horizontal: 24),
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
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Text(
                                                    'DRDOCTOR  /  COMMUNITY ACCESS',
                                                    style: TextStyle(
                                                        color: const Color(0xFF802521),
                                                        fontSize: 21,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.25,
                                                    ),
                                                ),
                                                Text(
                                                    'INTAKE PASS',
                                                    style: TextStyle(
                                                        color: const Color(0xFF423F37),
                                                        fontSize: 19,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1,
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
                                top: 22,
                                left: 26,
                                right: 26,
                                bottom: 26,
                            ),
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFFEBE1CE),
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
                                spacing: 23,
                                children: [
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
                                                    'Access Terminal',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 32,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Text(
                                                    'NEW ACCOUNT',
                                                    style: TextStyle(
                                                        color: const Color(0xFF802521),
                                                        fontSize: 17,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.15,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 64,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 12,
                                            children: [
                                                Container(
                                                    width: 326,
                                                    height: 64,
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
                                                        children: [
                                                            Text(
                                                                'Log in',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 26,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        height: 64,
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: ShapeDecoration(
                                                            color: const Color(0xFFB3643B),
                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                        ),
                                                        child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            children: [
                                                                Text(
                                                                    'Register',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFFF5EDDD),
                                                                        fontSize: 26,
                                                                        fontFamily: 'Outfit',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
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
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 26,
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
                                                                'Username',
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
                                                                            'Choose a username',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF7A766E),
                                                                                fontSize: 24,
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
                                                                'Email',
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
                                                                            'Enter your email',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF7A766E),
                                                                                fontSize: 24,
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
                                                                'Password',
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
                                                                            'Create a password',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF7A766E),
                                                                                fontSize: 24,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w400,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 38,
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
                                                    'Create account',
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
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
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
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                spacing: 15,
                                children: [
                                    Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Text(
                                                    'FIELD TIP',
                                                    style: TextStyle(
                                                        color: const Color(0xFF802521),
                                                        fontSize: 18,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    SizedBox(
                                        width: 560,
                                        child: Text(
                                            'Fork a clear to make it work for your own squad.',
                                            style: TextStyle(
                                                color: const Color(0xFF423F37),
                                                fontSize: 21,
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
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
)

Text(
    'DrDoctor',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'DOCTOR CHECKPOINT',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.25,
    ),
)
// ---
Text(
    '02 / INTAKE',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
    ),
)
// ---
Text(
    'RECRUIT BRIEFING',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.65,
    ),
)
// ---
Text(
    'Ready to\nreport in?',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 57,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
        height: 1.04,
    ),
)
// ---
Text(
    'Pick a codename and share your first Arknights clear.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'DRDOCTOR  /  COMMUNITY ACCESS',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.25,
    ),
)
// ---
Text(
    'INTAKE PASS',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
    ),
)
// ---
Text(
    'Access Terminal',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 32,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'NEW ACCOUNT',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 17,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.15,
    ),
)
// ---
Text(
    'Log in',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Register',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Username',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Choose a username',
    style: TextStyle(
        color: const Color(0xFF7A766E),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Email',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Enter your email',
    style: TextStyle(
        color: const Color(0xFF7A766E),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Password',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Create a password',
    style: TextStyle(
        color: const Color(0xFF7A766E),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Create account',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'FIELD TIP',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
    ),
)
// ---
Text(
    'Fork a clear to make it work for your own squad.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)