

using Scalar = double;

constexpr float PI = 3.14159265358979323846;

struct Point{
    Scalar x;
    Scalar y;
};

struct LineSegment {
    Point start;
    Point end;
};

struct Angle {
    Scalar radians;
};

struct Arc {
    Point center;
    Scalar radius;
    Angle start_angle;
    Angle sweep_angle;
};

struct Capsule {
    Point start;
    Point end;
    Scalar radius;
};

