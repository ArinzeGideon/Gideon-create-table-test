CREATE TABLE flight_bookings (
    passenger_id  INT            NOT NULL,
    flight_id     INT            NOT NULL,
    seat_number   VARCHAR(5)     NOT NULL,
    class         VARCHAR(20)    NOT NULL CHECK (class IN ('economy', 'business', 'first')),
    price         NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    booked_at     TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    status        VARCHAR(20)    NOT NULL CHECK (status IN ('confirmed', 'cancelled', 'pending'))
);


CREATE TABLE flight_bookings (
    passenger_id  INT,
    flight_id     INT,
    seat_number   VARCHAR(5),
    class         VARCHAR(20),
    price         NUMERIC(10, 2),
    booked_at     TIMESTAMPTZ     DEFAULT NOW(),
    status        VARCHAR(20),

    CONSTRAINT fbo_passenger_id_nn      CHECK (passenger_id IS NOT NULL),
    CONSTRAINT fbo_flight_id_nn         CHECK (flight_id IS NOT NULL),
    CONSTRAINT fbo_seat_number_nn       CHECK (seat_number IS NOT NULL),
    CONSTRAINT fbo_class_nn             CHECK (class IS NOT NULL),
    CONSTRAINT fbo_class_valid          CHECK (class IN ('economy', 'business', 'first')),
    CONSTRAINT fbo_price_nn             CHECK (price IS NOT NULL),
    CONSTRAINT fbo_price_positive       CHECK (price > 0),
    CONSTRAINT fbo_booked_at_nn         CHECK (booked_at IS NOT NULL),
    CONSTRAINT fbo_status_nn            CHECK (status IS NOT NULL),
    CONSTRAINT fbo_status_valid         CHECK (status IN ('confirmed', 'cancelled', 'pending')),
    CONSTRAINT fbo_seat_unique          UNIQUE (flight_id, seat_number)
);


-- Ensures no two passengers book the same seat on the same flight
CONSTRAINT fbo_seat_unique UNIQUE (flight_id, seat_number)