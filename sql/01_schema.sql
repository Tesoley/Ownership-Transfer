create table person (
    person_id integer primary key,
    full_name text not null,
    tax_id text unique
);

create table vehicle (
    vehicle_id integer primary key,
    vin varchar(17) not null unique,
    make text not null,
    model text not null,
    year smallint not null
);

create table registrar (
    registrar_id integer primary key,
    full_name text not null
);

create table documenttype (
    type_id integer primary key,
    name text not null unique
);

create table checktype (
    check_type_id integer primary key,
    code text not null unique,
    name text not null,
    source_registry text not null,
    subject text not null,
    is_blocking boolean not null,
    constraint checktype_subject_check check (subject in ('PERSON', 'DOCUMENT', 'VEHICLE', 'APPLICATION'))
);

create table application (
    application_id integer primary key,
    number text not null unique,
    vehicle_id integer not null references vehicle(vehicle_id),
    application_type text not null,
    created_by integer not null references registrar(registrar_id),
    status text not null,
    created_at timestamptz not null,
    closed_at timestamptz,
    close_reason text,
    constraint application_type_check check (application_type in ('Sale', 'Inheritance')),
    constraint application_status_check check (status in ('Submitted', 'Completed', 'Needs_info', 'Rejected', 'Withdraw'))
);

create table saleapplication (
    application_id integer primary key references application(application_id),
    seller_id integer references person(person_id),
    buyer_id integer references person(person_id),
    constraint sale_participants_check check (seller_id != buyer_id)
);

create table inheritanceapplication (
    application_id integer primary key references application(application_id),
    heir_id integer references person(person_id),
    previous_owner_id integer references person(person_id),
    relationship text,
    constraint inheritance_participants_check check (heir_id != previous_owner_id)
);

create table applicationdocument (
    document_id integer primary key,
    application_id integer not null references application(application_id),
    type_id integer not null references documenttype(type_id),
    person_id integer references person(person_id),
    submitted_at timestamptz not null,
    document_ref text not null,
    constraint application_document_key unique (application_id, document_id)
);

create table verification (
    verification_id integer primary key,
    application_id integer not null references application(application_id),
    check_type_id integer not null references checktype(check_type_id),
    registrar_id integer not null references registrar(registrar_id),
    person_id integer references person(person_id),
    document_id integer,
    checked_at timestamptz not null,
    result text not null,
    reason text,
    constraint verification_result_check check (result in ('Pass', 'Fail')),
    constraint verification_application_document_fk foreign key (application_id, document_id) references applicationdocument(application_id, document_id)
);

create table ownership (
    ownership_id integer primary key,
    vehicle_id integer not null references vehicle(vehicle_id),
    person_id integer not null references person(person_id),
    application_id integer unique references application(application_id),
    valid_from date not null,
    valid_to date,
    constraint ownership_dates_check check (valid_to is null or valid_to >= valid_from)
);

-- не більше одного поточного власника автомобіля
create unique index ownership_one_current_per_vehicle
    on ownership (vehicle_id)
    where valid_to is null;

-- не більше однієї активної заяви на автомобіль
create unique index application_one_active_per_vehicle
    on application (vehicle_id)
    where status in ('Submitted', 'Needs_info');