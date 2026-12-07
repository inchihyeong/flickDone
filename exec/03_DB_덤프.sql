-- Flickdone portable restore: source develop 1f5a7e29, migrations 0000..0034.
-- PostgreSQL 17 / pgvector 0.8.7 fresh database + public dummy pricing policy.
-- NOT a dump of Dev/QA/customer data. No users, credentials, orders or stored files.
-- pg_dump output unchanged except: extension statements moved here and NOLOGIN role pre-created.
-- Restore only to a new database. Do not also apply this file to an already migrated DB.
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
DO $$ BEGIN
 IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='orinu_stats_reader') THEN
  CREATE ROLE orinu_stats_reader NOLOGIN;
 END IF;
END $$;
--
-- PostgreSQL database dump
--

\restrict NgUUTXnCKX1PZYEca9Fhbccu30ef2De9bgzge94hUbfCUDdpstMGboz6Vbwd2M6

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg12+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg12+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA drizzle;


--
-- Name: stats; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA stats;


--
-- Name: actor_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.actor_type AS ENUM (
    'CUSTOMER',
    'OPERATOR',
    'SYSTEM',
    'EXTERNAL'
);


--
-- Name: ai_call_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.ai_call_kind AS ENUM (
    'NL3D_INTERPRET',
    'INTERPRET',
    'SPEC_READ',
    'DFM_EXPLAIN',
    'EMBED',
    'STATS_ASK'
);


--
-- Name: analysis_failure_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.analysis_failure_reason AS ENUM (
    'PARSE_ERROR',
    'WORKER_ERROR',
    'QUEUE_TIMEOUT'
);


--
-- Name: analysis_job_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.analysis_job_status AS ENUM (
    'QUEUED',
    'RUNNING',
    'SUCCEEDED',
    'FAILED'
);


--
-- Name: analysis_trigger; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.analysis_trigger AS ENUM (
    'UPLOAD',
    'CUSTOMER_RETRY',
    'OPERATOR_REANALYZE'
);


--
-- Name: calc_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.calc_status AS ENUM (
    'COMPUTED',
    'NOT_COMPUTED'
);


--
-- Name: consent_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.consent_kind AS ENUM (
    'TERMS_OF_SERVICE',
    'PRIVACY_POLICY'
);


--
-- Name: dfm_rule_code; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.dfm_rule_code AS ENUM (
    'BUILD_VOLUME',
    'MESH_ERROR',
    'MIN_WALL',
    'MIN_FEATURE',
    'OVERHANG',
    'ENCLOSED_CAVITY'
);


--
-- Name: dfm_verdict; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.dfm_verdict AS ENUM (
    'PASS',
    'WARN',
    'FAIL'
);


--
-- Name: event_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.event_source AS ENUM (
    'WEB',
    'MES'
);


--
-- Name: explanation_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.explanation_source AS ENUM (
    'DEFAULT',
    'AI'
);


--
-- Name: file_format; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.file_format AS ENUM (
    'STL',
    'OBJ',
    'PDF',
    'PNG',
    'JPG'
);


--
-- Name: file_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.file_kind AS ENUM (
    'MODEL',
    'SPEC_DOC'
);


--
-- Name: file_reject_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.file_reject_reason AS ENUM (
    'FILE_TOO_LARGE',
    'UNSUPPORTED_FILE_FORMAT'
);


--
-- Name: file_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.file_status AS ENUM (
    'UPLOADING',
    'UPLOADED',
    'INVALID'
);


--
-- Name: finish_pricing_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.finish_pricing_type AS ENUM (
    'PER_ITEM',
    'PER_SURFACE'
);


--
-- Name: idempotency_scope; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.idempotency_scope AS ENUM (
    'USER',
    'GUEST',
    'SERVICE'
);


--
-- Name: idempotency_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.idempotency_status AS ENUM (
    'IN_PROGRESS',
    'COMPLETED'
);


--
-- Name: length_unit; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.length_unit AS ENUM (
    'MM',
    'INCH'
);


--
-- Name: measured_target; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.measured_target AS ENUM (
    'ORIGINAL',
    'REPAIRED'
);


--
-- Name: model_job_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.model_job_kind AS ENUM (
    'GENERATE',
    'SHAPE_EDIT',
    'PRECISE_EDIT'
);


--
-- Name: model_job_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.model_job_status AS ENUM (
    'WAITING_GPU',
    'GPU_RUNNING',
    'WAITING_CPU',
    'CPU_RUNNING',
    'SUCCEEDED',
    'FAILED',
    'CANCELED'
);


--
-- Name: not_applied_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.not_applied_reason AS ENUM (
    'LATE',
    'DUPLICATE'
);


--
-- Name: notification_channel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.notification_channel AS ENUM (
    'EMAIL'
);


--
-- Name: notification_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.notification_status AS ENUM (
    'PENDING',
    'SENDING',
    'SENT',
    'FAILED',
    'CANCELLED'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'RECEIVED',
    'REVIEWING',
    'QUEUED',
    'PRINTING',
    'COMPLETED',
    'SHIPPED',
    'CANCELLED',
    'REJECTED'
);


--
-- Name: orientation; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.orientation AS ENUM (
    'ORIGINAL',
    'X_UP',
    'Y_UP'
);


--
-- Name: outbox_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.outbox_status AS ENUM (
    'PENDING',
    'PUBLISHED'
);


--
-- Name: payment_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_kind AS ENUM (
    'PAYMENT',
    'REFUND'
);


--
-- Name: payment_provider; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_provider AS ENUM (
    'MANUAL',
    'PG'
);


--
-- Name: payment_purpose; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_purpose AS ENUM (
    'ORDER',
    'REMAKE'
);


--
-- Name: payment_result; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_result AS ENUM (
    'SUCCEEDED',
    'FAILED'
);


--
-- Name: payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_status AS ENUM (
    'UNPAID',
    'PAID',
    'REFUND_REQUESTED',
    'REFUNDED'
);


--
-- Name: policy_setting_key; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.policy_setting_key AS ENUM (
    'PRICING',
    'RAG',
    'DFM',
    'REVIEW',
    'CALENDAR',
    'ORDER'
);


--
-- Name: policy_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.policy_status AS ENUM (
    'ACTIVE',
    'RETIRED'
);


--
-- Name: pricing_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.pricing_source AS ENUM (
    'ENGINE',
    'MANUAL'
);


--
-- Name: quote_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.quote_status AS ENUM (
    'DRAFT',
    'IN_REVIEW',
    'QUOTED',
    'ACCEPTED',
    'REJECTED',
    'EXPIRED'
);


--
-- Name: remake_fault; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.remake_fault AS ENUM (
    'COMPANY',
    'CUSTOMER'
);


--
-- Name: repair_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.repair_status AS ENUM (
    'NOT_NEEDED',
    'SUCCEEDED',
    'FAILED'
);


--
-- Name: review_task_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.review_task_status AS ENUM (
    'OPEN',
    'APPROVED',
    'ADJUSTED',
    'REJECTED'
);


--
-- Name: revision_created_by_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.revision_created_by_type AS ENUM (
    'CUSTOMER',
    'OPERATOR'
);


--
-- Name: service_scope; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.service_scope AS ENUM (
    'PRODUCTION_READ',
    'PRODUCTION_EVENT_WRITE',
    'SHIPMENT_WRITE',
    'GPU_WORKER'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'CUSTOMER',
    'OPERATOR',
    'ADMIN'
);


--
-- Name: user_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_status AS ENUM (
    'INVITED',
    'ACTIVE',
    'DISABLED'
);


--
-- Name: user_token_purpose; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_token_purpose AS ENUM (
    'INVITE',
    'PASSWORD_RESET'
);


--
-- Name: reject_order_status_event_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.reject_order_status_event_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'order_status_events is append-only (% on %)', TG_OP, OLD.id
    USING ERRCODE = 'raise_exception';
END;
$$;


--
-- Name: row_too_large(); Type: FUNCTION; Schema: stats; Owner: -
--

CREATE FUNCTION stats.row_too_large() RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'STATS_ROW_TOO_LARGE' USING ERRCODE = '54000';
END $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: -
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: -
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: -
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: ai_call_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_call_logs (
    id uuid NOT NULL,
    kind public.ai_call_kind NOT NULL,
    quote_id uuid,
    mesh_analysis_id uuid,
    print_history_id uuid,
    embedding_version character varying(32),
    round integer,
    attempt_no integer,
    input_file_id uuid,
    input_text text,
    raw_output text,
    result jsonb,
    schema_valid boolean,
    model character varying(100),
    prompt_version character varying(32),
    latency_ms integer,
    error character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: analysis_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.analysis_jobs (
    id uuid NOT NULL,
    file_id uuid NOT NULL,
    trigger public.analysis_trigger NOT NULL,
    analysis_key character varying(128),
    analyzer_version character varying(32) NOT NULL,
    status public.analysis_job_status DEFAULT 'QUEUED'::public.analysis_job_status NOT NULL,
    failure_reason public.analysis_failure_reason,
    attempts integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 3 NOT NULL,
    attempt_id uuid,
    lease_until timestamp with time zone,
    attempt_started_at timestamp with time zone,
    attempt_deadline_at timestamp with time zone,
    next_attempt_at timestamp with time zone,
    queue_deadline_at timestamp with time zone NOT NULL,
    job_deadline_at timestamp with time zone NOT NULL,
    last_published_at timestamp with time zone,
    post_process_started_at timestamp with time zone,
    post_process_completed_at timestamp with time zone,
    post_process_attempts integer DEFAULT 0 NOT NULL,
    last_error text,
    mesh_analysis_id uuid,
    reused boolean DEFAULT false NOT NULL,
    queued_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone
);


--
-- Name: daily_sequences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_sequences (
    prefix character varying(8) NOT NULL,
    biz_date date NOT NULL,
    last_value integer DEFAULT 0 NOT NULL
);


--
-- Name: dfm_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dfm_results (
    id uuid NOT NULL,
    quote_revision_item_id uuid NOT NULL,
    rule_code public.dfm_rule_code NOT NULL,
    verdict public.dfm_verdict NOT NULL,
    measured_value numeric,
    threshold numeric,
    explanation text,
    explanation_source public.explanation_source DEFAULT 'DEFAULT'::public.explanation_source NOT NULL,
    explanation_model character varying(100),
    explanation_prompt_version character varying(32),
    ack_required boolean DEFAULT true NOT NULL
);


--
-- Name: exhibits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exhibits (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    number integer NOT NULL,
    title character varying(200) NOT NULL,
    description text NOT NULL,
    audio_key character varying(64),
    hidden_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    image_key character varying(64),
    model_key character varying(64),
    default_material_code character varying(32),
    default_finish_codes character varying(32)[] DEFAULT '{}'::character varying[] NOT NULL,
    default_layer_height_mm numeric(4,2),
    rights_note text,
    rights_confirmed_at timestamp with time zone,
    artist character varying(100)
);


--
-- Name: finishes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finishes (
    id uuid NOT NULL,
    code character varying(32) NOT NULL,
    name character varying(100) NOT NULL,
    required boolean DEFAULT false NOT NULL,
    pricing_type public.finish_pricing_type NOT NULL,
    base_krw integer DEFAULT 0 NOT NULL,
    krw_per_cm2 integer DEFAULT 0 NOT NULL,
    overhang_multiplier numeric(4,2) DEFAULT '1'::numeric NOT NULL,
    lead_time_add_days integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: guest_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.guest_sessions (
    id uuid NOT NULL,
    token_hash character(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    claimed_by uuid,
    closed_at timestamp with time zone,
    purged_at timestamp with time zone
);


--
-- Name: idempotency_keys; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.idempotency_keys (
    scope_type public.idempotency_scope NOT NULL,
    scope_id uuid NOT NULL,
    key character varying(128) NOT NULL,
    request_hash character(64) NOT NULL,
    status public.idempotency_status DEFAULT 'IN_PROGRESS'::public.idempotency_status NOT NULL,
    owner_token uuid NOT NULL,
    locked_until timestamp with time zone NOT NULL,
    response_status integer,
    response_body jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL
);


--
-- Name: login_attempts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.login_attempts (
    subject_key character varying(160) NOT NULL,
    failed_count integer DEFAULT 0 NOT NULL,
    window_started_at timestamp with time zone NOT NULL,
    delay_until timestamp with time zone
);


--
-- Name: machine_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.machine_profiles (
    id uuid NOT NULL,
    code character varying(32) NOT NULL,
    name character varying(100) NOT NULL,
    build_x_mm integer NOT NULL,
    build_y_mm integer NOT NULL,
    build_z_mm integer NOT NULL,
    setup_seconds integer NOT NULL,
    hourly_rate_krw integer NOT NULL,
    layer_heights_mm numeric(4,2)[] NOT NULL,
    default_layer_height_mm numeric(4,2) NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: master_mode_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.master_mode_settings (
    id smallint DEFAULT 1 NOT NULL,
    enabled boolean DEFAULT false NOT NULL,
    delay_seconds integer DEFAULT 60 NOT NULL,
    subject_ko character varying(40),
    customer_ids uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    source_file_id uuid,
    preview_key character varying(64),
    model_name character varying(255),
    mesh jsonb,
    updated_by uuid,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    dfm_check_enabled boolean DEFAULT true NOT NULL,
    CONSTRAINT master_mode_settings_single_row CHECK ((id = 1))
);


--
-- Name: material_finishes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.material_finishes (
    material_id uuid NOT NULL,
    finish_id uuid NOT NULL
);


--
-- Name: materials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materials (
    id uuid NOT NULL,
    code character varying(32) NOT NULL,
    name character varying(100) NOT NULL,
    price_per_cm3_krw integer NOT NULL,
    density_g_cm3 numeric(6,3) NOT NULL,
    support_factor numeric(5,3) NOT NULL,
    min_wall_mm numeric(4,2) NOT NULL,
    sec_per_layer jsonb NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: mesh_analyses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mesh_analyses (
    id uuid NOT NULL,
    analysis_key character varying(128) NOT NULL,
    analyzer_version character varying(32) NOT NULL,
    settings_hash character varying(64) NOT NULL,
    unit public.length_unit NOT NULL,
    measured_target public.measured_target NOT NULL,
    repair_status public.repair_status NOT NULL,
    output_storage_key character varying(255),
    preview_storage_key character varying(255),
    bbox_x_mm numeric,
    bbox_y_mm numeric,
    bbox_z_mm numeric,
    orientations jsonb,
    volume_mm3 numeric(14,3),
    surface_area_mm2 numeric(14,3),
    overhang_ratio numeric,
    is_watertight boolean,
    is_manifold boolean,
    has_self_intersection boolean,
    triangle_count integer,
    wall_thickness_p01_mm numeric,
    min_feature_mm numeric,
    has_enclosed_cavity boolean,
    features jsonb,
    embedding public.vector,
    embedding_version character varying(32),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    measurement_status jsonb,
    wall_local_min_mm numeric,
    pin_split jsonb,
    mesh_errors jsonb
);


--
-- Name: model_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.model_jobs (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    customer_id uuid NOT NULL,
    kind public.model_job_kind NOT NULL,
    source_file_id uuid,
    interpretation_id character varying(64),
    plan jsonb NOT NULL,
    output jsonb NOT NULL,
    status public.model_job_status NOT NULL,
    stage character varying(32),
    attempt_id uuid,
    attempts integer DEFAULT 0 NOT NULL,
    lease_until timestamp with time zone,
    gpu_output jsonb,
    result jsonb,
    failure jsonb,
    result_file_id uuid,
    job_deadline_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    started_at timestamp with time zone,
    source_job_id uuid,
    demo boolean DEFAULT false NOT NULL,
    CONSTRAINT model_jobs_one_source CHECK (((source_file_id IS NULL) OR (source_job_id IS NULL))),
    CONSTRAINT model_jobs_source_kind CHECK (((kind = 'GENERATE'::public.model_job_kind) = ((source_file_id IS NULL) AND (source_job_id IS NULL))))
);


--
-- Name: notification_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_documents (
    notification_id uuid NOT NULL,
    file_name character varying(80) NOT NULL,
    content bytea NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    order_id uuid,
    quote_id uuid,
    channel public.notification_channel DEFAULT 'EMAIL'::public.notification_channel NOT NULL,
    template character varying(40) NOT NULL,
    recipient_email character varying(255) NOT NULL,
    dedupe_key character varying(160) NOT NULL,
    status public.notification_status DEFAULT 'PENDING'::public.notification_status NOT NULL,
    lease_until timestamp with time zone,
    send_token uuid,
    attempts integer DEFAULT 0 NOT NULL,
    last_error text,
    next_attempt_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    sent_at timestamp with time zone
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id uuid NOT NULL,
    item_no character varying(28) NOT NULL,
    order_id uuid NOT NULL,
    quote_revision_item_id uuid NOT NULL,
    file_id uuid NOT NULL,
    output_mesh_analysis_id uuid,
    material_code character varying(32) NOT NULL,
    quantity integer NOT NULL,
    layer_height_mm numeric(4,2) NOT NULL,
    finish_codes character varying(32)[] NOT NULL,
    orientation public.orientation NOT NULL,
    requested_due_date date,
    unit_price_krw integer NOT NULL,
    quantity_discount_rate numeric(5,4) NOT NULL,
    pricing_source public.pricing_source NOT NULL,
    line_fixed_cost_krw integer NOT NULL,
    line_total_krw bigint NOT NULL,
    currency character varying(3) DEFAULT 'KRW'::character varying NOT NULL,
    remake_count integer DEFAULT 0 NOT NULL,
    external_ref character varying(64),
    acknowledged_warn_rules public.dfm_rule_code[] DEFAULT '{}'::public.dfm_rule_code[] NOT NULL
);


--
-- Name: order_status_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_status_events (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    seq integer NOT NULL,
    from_status public.order_status,
    to_status public.order_status NOT NULL,
    applied boolean NOT NULL,
    not_applied_reason public.not_applied_reason,
    is_rollback boolean DEFAULT false NOT NULL,
    rollback_item_nos jsonb,
    fault public.remake_fault,
    remake_charge_krw bigint,
    reason text,
    actor_type public.actor_type NOT NULL,
    actor_user_id uuid,
    service_client_id uuid,
    source public.event_source NOT NULL,
    occurred_at timestamp with time zone NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    remake_due_date date,
    CONSTRAINT order_status_events_customer_fault_charge CHECK (((COALESCE((fault = 'CUSTOMER'::public.remake_fault), false) = (remake_charge_krw IS NOT NULL)) AND (COALESCE((fault = 'CUSTOMER'::public.remake_fault), false) = (remake_due_date IS NOT NULL)))),
    CONSTRAINT order_status_events_rollback_fault CHECK (((NOT is_rollback) OR (fault IS NOT NULL)))
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid NOT NULL,
    order_no character varying(24) NOT NULL,
    customer_id uuid NOT NULL,
    quote_id uuid NOT NULL,
    quote_revision_id uuid NOT NULL,
    status public.order_status DEFAULT 'RECEIVED'::public.order_status NOT NULL,
    status_occurred_at timestamp with time zone DEFAULT now() NOT NULL,
    production_started_at timestamp with time zone,
    printing_started_at timestamp with time zone,
    remake_count integer DEFAULT 0 NOT NULL,
    remake_charge_krw bigint DEFAULT 0 NOT NULL,
    remake_charge_vat_krw bigint DEFAULT 0 NOT NULL,
    payment_status public.payment_status DEFAULT 'UNPAID'::public.payment_status NOT NULL,
    items_total_krw bigint NOT NULL,
    total_krw bigint NOT NULL,
    vat_krw bigint NOT NULL,
    vat_rate numeric(5,4) NOT NULL,
    currency character varying(3) DEFAULT 'KRW'::character varying NOT NULL,
    review_flags jsonb DEFAULT '[]'::jsonb NOT NULL,
    lead_time_business_days integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    dfm_warn_acknowledged_at timestamp with time zone,
    recipient_name character varying(50),
    recipient_phone character varying(20),
    shipping_postal_code character varying(5),
    shipping_address1 character varying(200),
    shipping_address2 character varying(200),
    shipping_note character varying(200),
    shipping_privacy_agreed_at timestamp with time zone,
    status_notifications boolean DEFAULT true NOT NULL,
    payment_due_date date,
    CONSTRAINT orders_shipping_complete CHECK ((((recipient_name IS NULL) = (recipient_phone IS NULL)) AND ((recipient_name IS NULL) = (shipping_postal_code IS NULL)) AND ((recipient_name IS NULL) = (shipping_address1 IS NULL)) AND ((recipient_name IS NOT NULL) OR ((shipping_address2 IS NULL) AND (shipping_note IS NULL))) AND ((recipient_name IS NULL) OR (shipping_privacy_agreed_at IS NOT NULL))))
);


--
-- Name: outbox_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outbox_events (
    id uuid NOT NULL,
    event_type character varying(40) NOT NULL,
    aggregate_id uuid NOT NULL,
    payload jsonb NOT NULL,
    status public.outbox_status DEFAULT 'PENDING'::public.outbox_status NOT NULL,
    publish_attempts integer DEFAULT 0 NOT NULL,
    available_at timestamp with time zone DEFAULT now() NOT NULL,
    last_error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    published_at timestamp with time zone
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    kind public.payment_kind NOT NULL,
    purpose public.payment_purpose DEFAULT 'ORDER'::public.payment_purpose NOT NULL,
    provider public.payment_provider DEFAULT 'MANUAL'::public.payment_provider NOT NULL,
    method character varying(40),
    status public.payment_result NOT NULL,
    amount_krw bigint NOT NULL,
    currency character varying(3) DEFAULT 'KRW'::character varying NOT NULL,
    provider_ref character varying(128),
    memo text,
    confirmed_by uuid,
    occurred_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: policy_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.policy_settings (
    key public.policy_setting_key NOT NULL,
    value jsonb NOT NULL,
    updated_by uuid,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: pricing_policies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pricing_policies (
    id uuid NOT NULL,
    version character varying(40) NOT NULL,
    status public.policy_status NOT NULL,
    snapshot jsonb NOT NULL,
    change_note text,
    published_by uuid,
    effective_from timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: print_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.print_history (
    id uuid NOT NULL,
    history_no character varying(20) NOT NULL,
    printed_date date NOT NULL,
    shape_ref character varying(20),
    material_code character varying(32) NOT NULL,
    layer_height_mm numeric(4,2) NOT NULL,
    quantity integer NOT NULL,
    predicted_print_seconds integer NOT NULL,
    actual_print_seconds integer NOT NULL,
    predicted_material_mm3 numeric(14,3) NOT NULL,
    actual_material_mm3 numeric(14,3) NOT NULL,
    defect boolean DEFAULT false NOT NULL,
    defect_type character varying(40),
    reprinted boolean DEFAULT false NOT NULL,
    features jsonb,
    embedding public.vector,
    embedding_version character varying(32)
);


--
-- Name: quote_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_items (
    id uuid NOT NULL,
    quote_id uuid NOT NULL,
    item_no integer NOT NULL,
    file_id uuid NOT NULL,
    material_code character varying(32),
    quantity integer,
    finish_codes character varying(32)[] DEFAULT '{}'::character varying[] NOT NULL,
    layer_height_mm numeric(4,2),
    requested_material_text text,
    requested_finish_text text,
    draft_options jsonb,
    added_at timestamp with time zone DEFAULT now() NOT NULL,
    removed_at timestamp with time zone,
    CONSTRAINT quote_items_item_no_range CHECK (((item_no >= 1) AND (item_no <= 99))),
    CONSTRAINT quote_items_quantity_range CHECK (((quantity IS NULL) OR ((quantity >= 1) AND (quantity <= 10000))))
);


--
-- Name: quote_revision_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_revision_items (
    id uuid NOT NULL,
    quote_revision_id uuid NOT NULL,
    quote_id uuid NOT NULL,
    quote_item_id uuid NOT NULL,
    item_no integer NOT NULL,
    file_id uuid NOT NULL,
    calc_status public.calc_status NOT NULL,
    pricing_source public.pricing_source,
    mesh_analysis_id uuid,
    output_mesh_analysis_id uuid,
    material_code character varying(32),
    requested_material_text text,
    requested_finish_text text,
    quantity integer,
    finish_codes character varying(32)[] DEFAULT '{}'::character varying[] NOT NULL,
    layer_height_mm numeric(4,2),
    orientation public.orientation,
    material_cost_krw integer,
    machine_cost_krw integer,
    finish_cost_krw integer,
    line_fixed_cost_krw integer,
    rag_time_factor numeric(6,4),
    rag_material_factor numeric(6,4),
    cost_krw integer,
    margin_rate numeric(5,4),
    margin_krw integer,
    unit_price_krw integer,
    quantity_discount_rate numeric(5,4),
    line_total_krw bigint,
    lead_time_business_days integer,
    dfm_verdict public.dfm_verdict,
    breakdown jsonb,
    CONSTRAINT quote_revision_items_quantity_range CHECK (((quantity IS NULL) OR ((quantity >= 1) AND (quantity <= 10000))))
);


--
-- Name: quote_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_revisions (
    id uuid NOT NULL,
    quote_id uuid NOT NULL,
    revision_no integer NOT NULL,
    pricing_policy_id uuid NOT NULL,
    machine_profile_code character varying(32) NOT NULL,
    embedding_version character varying(32),
    created_by_type public.revision_created_by_type NOT NULL,
    created_by uuid,
    change_reason text,
    requested_due_date date,
    items_total_krw bigint,
    total_krw bigint,
    vat_rate numeric(5,4) NOT NULL,
    vat_krw bigint,
    currency character varying(3) DEFAULT 'KRW'::character varying NOT NULL,
    lead_time_business_days integer,
    dfm_verdict public.dfm_verdict,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: quotes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quotes (
    id uuid NOT NULL,
    quote_no character varying(20) NOT NULL,
    customer_id uuid,
    guest_session_id uuid,
    status public.quote_status DEFAULT 'DRAFT'::public.quote_status NOT NULL,
    request_text text,
    spec_file_id uuid,
    customer_note text,
    requested_due_date date,
    needs_review boolean DEFAULT false NOT NULL,
    source_order_id uuid,
    current_revision_no integer,
    expires_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT quotes_owner_xor CHECK (((customer_id IS NOT NULL) <> (guest_session_id IS NOT NULL)))
);


--
-- Name: rag_matches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_matches (
    id uuid NOT NULL,
    quote_revision_item_id uuid NOT NULL,
    print_history_id uuid NOT NULL,
    rank integer NOT NULL,
    similarity numeric(6,4) NOT NULL,
    time_ratio numeric(8,4) NOT NULL,
    material_ratio numeric(8,4) NOT NULL,
    excluded boolean DEFAULT false NOT NULL
);


--
-- Name: rate_limit_counters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rate_limit_counters (
    counter_key character varying(160) NOT NULL,
    window_started_at timestamp with time zone NOT NULL,
    count integer DEFAULT 0 NOT NULL
);


--
-- Name: refresh_families; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_families (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    remember_me boolean DEFAULT false NOT NULL
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid NOT NULL,
    token_version integer NOT NULL,
    token_hash character(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    grace_used_at timestamp with time zone,
    revoked_at timestamp with time zone
);


--
-- Name: review_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review_tasks (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    quote_id uuid NOT NULL,
    quote_revision_id uuid NOT NULL,
    status public.review_task_status DEFAULT 'OPEN'::public.review_task_status NOT NULL,
    reasons jsonb NOT NULL,
    assignee_id uuid,
    resolution_note text,
    rejection_reason text,
    expected_reply_at timestamp with time zone,
    resolved_by uuid,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: service_clients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_clients (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    name character varying(100) NOT NULL,
    token_hash character(64) NOT NULL,
    scopes public.service_scope[] NOT NULL,
    revoked_at timestamp with time zone
);


--
-- Name: uploaded_files; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uploaded_files (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    owner_id uuid,
    guest_session_id uuid,
    kind public.file_kind NOT NULL,
    format public.file_format NOT NULL,
    original_name character varying(255),
    upload_key character varying(255) NOT NULL,
    storage_key character varying(255),
    size_bytes bigint,
    sha256 character(64),
    unit public.length_unit NOT NULL,
    status public.file_status DEFAULT 'UPLOADING'::public.file_status NOT NULL,
    reject_reason public.file_reject_reason,
    current_analysis_job_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    purged_at timestamp with time zone,
    CONSTRAINT uploaded_files_owner_xor CHECK (((owner_id IS NOT NULL) <> (guest_session_id IS NOT NULL)))
);


--
-- Name: user_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_addresses (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    user_id uuid NOT NULL,
    label character varying(30),
    recipient_name character varying(50) NOT NULL,
    recipient_phone character varying(20) NOT NULL,
    postal_code character varying(5) NOT NULL,
    address1 character varying(200) NOT NULL,
    address2 character varying(200) NOT NULL,
    note character varying(200),
    is_default boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_consents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    kind public.consent_kind NOT NULL,
    version character varying(40) NOT NULL,
    agreed_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    purpose public.user_token_purpose NOT NULL,
    token_hash character(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    public_id character varying(24) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255),
    name character varying(100),
    phone character varying(30),
    role public.user_role NOT NULL,
    status public.user_status NOT NULL,
    token_version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: order_items; Type: VIEW; Schema: stats; Owner: -
--

CREATE VIEW stats.order_items AS
 SELECT o.order_no,
    i.item_no,
    o.status AS order_status,
    o.created_at AS ordered_at,
    ((o.created_at AT TIME ZONE 'Asia/Seoul'::text))::date AS ordered_on,
    i.material_code,
    i.quantity,
    i.layer_height_mm,
    i.finish_codes,
    i.pricing_source,
    i.unit_price_krw,
    i.line_total_krw,
    i.remake_count
   FROM (public.order_items i
     JOIN public.orders o ON ((o.id = i.order_id)));


--
-- Name: orders; Type: VIEW; Schema: stats; Owner: -
--

CREATE VIEW stats.orders AS
 SELECT order_no,
    status,
    payment_status,
    created_at,
    ((created_at AT TIME ZONE 'Asia/Seoul'::text))::date AS created_on,
    items_total_krw,
    total_krw,
    vat_krw,
    remake_count,
    remake_charge_krw,
    lead_time_business_days,
    (( SELECT count(*) AS count
           FROM public.order_items i
          WHERE (i.order_id = o.id)))::integer AS items_count
   FROM public.orders o;


--
-- Name: quotes; Type: VIEW; Schema: stats; Owner: -
--

CREATE VIEW stats.quotes AS
 SELECT q.quote_no,
        CASE
            WHEN ((q.status = 'QUOTED'::public.quote_status) AND ((q.expires_at IS NULL) OR (q.expires_at <= now()))) THEN 'EXPIRED'::public.quote_status
            ELSE q.status
        END AS status,
    (q.customer_id IS NOT NULL) AS is_member,
    q.current_revision_no AS revision_no,
    q.created_at,
    ((q.created_at AT TIME ZONE 'Asia/Seoul'::text))::date AS created_on,
    q.expires_at,
    (( SELECT count(*) AS count
           FROM public.quote_items qi
          WHERE ((qi.quote_id = q.id) AND (qi.removed_at IS NULL))))::integer AS items_count,
    r.total_krw,
    r.vat_krw
   FROM (public.quotes q
     LEFT JOIN public.quote_revisions r ON (((r.quote_id = q.id) AND (r.revision_no = q.current_revision_no))))
  WHERE (q.deleted_at IS NULL);


--
-- Name: revenue; Type: VIEW; Schema: stats; Owner: -
--

CREATE VIEW stats.revenue AS
 WITH remake_charges AS (
         SELECT order_status_events.order_id,
            order_status_events.remake_charge_krw AS amount,
            row_number() OVER (PARTITION BY order_status_events.order_id ORDER BY order_status_events.seq) AS n
           FROM public.order_status_events
          WHERE (order_status_events.is_rollback AND order_status_events.applied AND (order_status_events.fault = 'CUSTOMER'::public.remake_fault) AND (order_status_events.remake_charge_krw > 0))
        ), remake_payments AS (
         SELECT payments.order_id,
            payments.occurred_at,
            row_number() OVER (PARTITION BY payments.order_id ORDER BY payments.created_at, payments.id) AS n
           FROM public.payments
          WHERE ((payments.kind = 'PAYMENT'::public.payment_kind) AND (payments.purpose = 'REMAKE'::public.payment_purpose) AND (payments.status = 'SUCCEEDED'::public.payment_result))
        ), ledger AS (
         SELECT p.occurred_at,
            'ORDER'::text AS kind,
            o.order_no,
            o.total_krw AS amount_krw
           FROM (public.payments p
             JOIN public.orders o ON ((o.id = p.order_id)))
          WHERE ((p.kind = 'PAYMENT'::public.payment_kind) AND (p.purpose = 'ORDER'::public.payment_purpose) AND (p.status = 'SUCCEEDED'::public.payment_result))
        UNION ALL
         SELECT rp.occurred_at,
            'REMAKE'::text,
            o.order_no,
            rc.amount
           FROM ((remake_payments rp
             JOIN remake_charges rc USING (order_id, n))
             JOIN public.orders o ON ((o.id = rp.order_id)))
        UNION ALL
         SELECT p.occurred_at,
            'REFUND'::text,
            o.order_no,
            (- o.total_krw)
           FROM (public.payments p
             JOIN public.orders o ON ((o.id = p.order_id)))
          WHERE ((p.kind = 'REFUND'::public.payment_kind) AND (p.purpose = 'ORDER'::public.payment_purpose) AND (p.status = 'SUCCEEDED'::public.payment_result))
        )
 SELECT occurred_at,
    ((occurred_at AT TIME ZONE 'Asia/Seoul'::text))::date AS occurred_on,
    kind,
    order_no,
    amount_krw
   FROM ledger;


--
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Data for Name: __drizzle_migrations; Type: TABLE DATA; Schema: drizzle; Owner: -
--

COPY drizzle.__drizzle_migrations (id, hash, created_at) FROM stdin;
1	2d2dc376db885156686c52171fee417521eb1a6dde103b55b486f515cb5321ea	1792396625926
2	dc956d48040655daaeaa0b7a5e502fa39816c1b01a57b89b71f9333f0eecbc47	1792396693326
3	e8617546da13209eb1b153914df8b595717f8a29160ecbfe38b52632dfe2d8d8	1792414434556
4	6f0bf4868165f8b29afa6d8838190da1033233e63f63ef81a7f73ff4d230043a	1792458010429
5	c09718639f749b87ce69a53de179ff2bb4a93f0e0403b4e4cd7e45abd7e23ac5	1792468241330
6	b944cf7f43cb2dee337c4e06ea47809bc09782bce2a053ba805e2d7c6f8afa28	1792645502951
7	287997efdd05ed28b864d808f8678a6d4bb981bbed76b3eea3bf1440551ceafb	1792647258168
8	19ff674f2575a70f7aabdc631c2d032402cfb32d72a8182cc2970e2dab1eac56	1792741680794
9	b1474119ec29673a7f3f961a5b1f33f0c3f97be8879bf27faa7b2962ce4cb316	1792974557286
10	ed17685976a420ddd1080b8499f1c656b13ff6aad3000de8a716e6ea5955b2c0	1792977976419
11	e94f05679801705266438acf499ca71702ebab3da0ea595774eee512c7cdda44	1792994298846
12	687f5d36eb35fcdbbe1b5eb728189f198a75286589445e114ce360880a4b100c	1793236618819
13	155a15ee83a6344011e839879f756cea43766900c85a340f1df6ba3e9e14e546	1793322726306
14	126f8ee8da6788e35fc4a7a062f851c826c91bfd20dd7da5a3e86c13fa633932	1793347182541
15	79eff2362cf11ced8d6c52675d797f44a40c7d60a01cf262b778cd0b80bcc755	1793501086738
16	0fbb52f3f9933609b66b2857ca2654240b6a45a4771568a43fa1654760c331be	1793600176163
17	95cd2904c57c5f85c6748c7468db754953eeb03036b060a0fcabe6d650bb0a2f	1793600481029
18	6f979c70338277708bf89b56a50c841e8412ceb9241573fa580df82bd429eea1	1793690692979
19	44eae69b4ebb51760d477bb5655051a525217b6d5e21812a5a0bc69a122f5e13	1793695509035
20	68196cb1a98f78696e2d953c9377954d5e1fd0088ccca9b21b68502e09104a18	1793755487774
21	c275eecb980802af0955590d3bd6488b417c80829de7537bd60068e5d296f2f7	1793864405168
22	aa584266119a4d591d9b2a18ccfbfcf104766718dd69e38f2de0366aba29d4ae	1793929137654
23	e911d4fea17f340750583c915575418b16c5c0c0d2705297bb58348736adc0a4	1794037465372
24	7940f231ddd859efa0fa6b959cb02c61ab2a0711c01a63a30f4ec1055f336fe2	1794063457352
25	3876753668a2217405592f151ce85c69be31862f67af537c2b23cb0602eb7d38	1794069378318
26	eb18777f22ccd84ac44ecc874dc340cf079279fcd10ee554b21e38d790085f92	1794292605252
27	0ba9b12bb8d06d60a13656fad6db35d46f8bae46333308de1bec6239b64de38b	1794323063145
28	e02da8835b22f5728d9d3116ba42f09e54518519ce7ac5b00c531d85529b5347	1794360961275
29	d4afcbc82dd32a8b159df45fd6938e1c074350e47071152885f775108faefbe0	1794387398512
30	46c714f18e6d7f971f0497f1eb26576d8aaec0f6cc749682ea26384fc389f62b	1794443270422
31	304410a17d609269f4d760bede215cc667aebc60c68b190d0bda612af39ccf5f	1794459615760
32	4b680ed3dd391e8f02a688d3120f0e10b7824fc74f2349f67a9e573ffd4ddb07	1794889223535
33	0854bc98eed7816c4ebbe997855471aaa2bcfc98a31aa79c8f4b2188c9fc6800	1795156258486
34	355b6a0549c29be0969feadde24212a3212ef6de7cb92249527d30175b05cbe9	1795172580697
35	037d9546d735a76add77cd5858f70d39a85f74cccb925f2792f6e369d0231a56	1795577475734
\.


--
-- Data for Name: ai_call_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ai_call_logs (id, kind, quote_id, mesh_analysis_id, print_history_id, embedding_version, round, attempt_no, input_file_id, input_text, raw_output, result, schema_valid, model, prompt_version, latency_ms, error, created_at) FROM stdin;
\.


--
-- Data for Name: analysis_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analysis_jobs (id, file_id, trigger, analysis_key, analyzer_version, status, failure_reason, attempts, max_attempts, attempt_id, lease_until, attempt_started_at, attempt_deadline_at, next_attempt_at, queue_deadline_at, job_deadline_at, last_published_at, post_process_started_at, post_process_completed_at, post_process_attempts, last_error, mesh_analysis_id, reused, queued_at, finished_at) FROM stdin;
\.


--
-- Data for Name: daily_sequences; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.daily_sequences (prefix, biz_date, last_value) FROM stdin;
\.


--
-- Data for Name: dfm_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dfm_results (id, quote_revision_item_id, rule_code, verdict, measured_value, threshold, explanation, explanation_source, explanation_model, explanation_prompt_version, ack_required) FROM stdin;
\.


--
-- Data for Name: exhibits; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exhibits (id, public_id, number, title, description, audio_key, hidden_at, created_at, updated_at, image_key, model_key, default_material_code, default_finish_codes, default_layer_height_mm, rights_note, rights_confirmed_at, artist) FROM stdin;
\.


--
-- Data for Name: finishes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finishes (id, code, name, required, pricing_type, base_krw, krw_per_cm2, overhang_multiplier, lead_time_add_days, active) FROM stdin;
97434521-4465-4f7d-8c79-cf4bd6e5e62c	BASIC	기본 후처리(세척·건조·경화)	t	PER_ITEM	2000	0	1.00	0	t
9d27a0bf-9c28-4a21-914e-1f038cc450b8	SUPPORT_REMOVAL	서포트 제거	t	PER_SURFACE	0	15	2.00	0	t
18a907f0-84d1-440e-ab4a-8c1464cc486d	SANDING	표면 연마	f	PER_SURFACE	0	40	1.00	1	t
6e66ab9d-7ccc-45f8-9573-f6e80e668266	PAINTING	도색(단색)	f	PER_SURFACE	0	80	1.00	2	t
ce3dce21-faea-4bb6-ae16-2729a282c352	CLEAR_COAT	투명 코팅	f	PER_SURFACE	0	60	1.00	1	t
\.


--
-- Data for Name: guest_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.guest_sessions (id, token_hash, created_at, last_seen_at, expires_at, claimed_by, closed_at, purged_at) FROM stdin;
\.


--
-- Data for Name: idempotency_keys; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.idempotency_keys (scope_type, scope_id, key, request_hash, status, owner_token, locked_until, response_status, response_body, created_at, expires_at) FROM stdin;
\.


--
-- Data for Name: login_attempts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.login_attempts (subject_key, failed_count, window_started_at, delay_until) FROM stdin;
\.


--
-- Data for Name: machine_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.machine_profiles (id, code, name, build_x_mm, build_y_mm, build_z_mm, setup_seconds, hourly_rate_krw, layer_heights_mm, default_layer_height_mm, active) FROM stdin;
39e8a944-7626-448f-8028-e3ed92035e17	SLA_F4	SLA 레진 프린터 (Form 4급)	200	125	210	600	12000	{0.05,0.10}	0.10	t
\.


--
-- Data for Name: master_mode_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.master_mode_settings (id, enabled, delay_seconds, subject_ko, customer_ids, source_file_id, preview_key, model_name, mesh, updated_by, updated_at, dfm_check_enabled) FROM stdin;
\.


--
-- Data for Name: material_finishes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.material_finishes (material_id, finish_id) FROM stdin;
76009f1c-8303-4d78-b014-d06ff1a2b902	97434521-4465-4f7d-8c79-cf4bd6e5e62c
76009f1c-8303-4d78-b014-d06ff1a2b902	9d27a0bf-9c28-4a21-914e-1f038cc450b8
76009f1c-8303-4d78-b014-d06ff1a2b902	18a907f0-84d1-440e-ab4a-8c1464cc486d
76009f1c-8303-4d78-b014-d06ff1a2b902	6e66ab9d-7ccc-45f8-9573-f6e80e668266
71de8ca8-ba0a-41b4-8fee-935e74ada21a	97434521-4465-4f7d-8c79-cf4bd6e5e62c
71de8ca8-ba0a-41b4-8fee-935e74ada21a	9d27a0bf-9c28-4a21-914e-1f038cc450b8
71de8ca8-ba0a-41b4-8fee-935e74ada21a	18a907f0-84d1-440e-ab4a-8c1464cc486d
71de8ca8-ba0a-41b4-8fee-935e74ada21a	6e66ab9d-7ccc-45f8-9573-f6e80e668266
a5a84110-5816-41cb-844c-eb4579eb37d7	97434521-4465-4f7d-8c79-cf4bd6e5e62c
a5a84110-5816-41cb-844c-eb4579eb37d7	9d27a0bf-9c28-4a21-914e-1f038cc450b8
a5a84110-5816-41cb-844c-eb4579eb37d7	18a907f0-84d1-440e-ab4a-8c1464cc486d
a5a84110-5816-41cb-844c-eb4579eb37d7	ce3dce21-faea-4bb6-ae16-2729a282c352
719eec74-c6f1-4bbc-b226-52e49acda27c	97434521-4465-4f7d-8c79-cf4bd6e5e62c
719eec74-c6f1-4bbc-b226-52e49acda27c	9d27a0bf-9c28-4a21-914e-1f038cc450b8
719eec74-c6f1-4bbc-b226-52e49acda27c	18a907f0-84d1-440e-ab4a-8c1464cc486d
e7be1a13-cf69-4fbf-b2dc-3ab4d2eae07c	97434521-4465-4f7d-8c79-cf4bd6e5e62c
e7be1a13-cf69-4fbf-b2dc-3ab4d2eae07c	9d27a0bf-9c28-4a21-914e-1f038cc450b8
01718223-ce42-430d-9141-561e7b6ea591	97434521-4465-4f7d-8c79-cf4bd6e5e62c
01718223-ce42-430d-9141-561e7b6ea591	9d27a0bf-9c28-4a21-914e-1f038cc450b8
29757bcb-89e2-4e7c-b035-d89868a47356	97434521-4465-4f7d-8c79-cf4bd6e5e62c
29757bcb-89e2-4e7c-b035-d89868a47356	9d27a0bf-9c28-4a21-914e-1f038cc450b8
29757bcb-89e2-4e7c-b035-d89868a47356	18a907f0-84d1-440e-ab4a-8c1464cc486d
\.


--
-- Data for Name: materials; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.materials (id, code, name, price_per_cm3_krw, density_g_cm3, support_factor, min_wall_mm, sec_per_layer, active) FROM stdin;
76009f1c-8303-4d78-b014-d06ff1a2b902	STD_GREY	스탠다드 그레이	350	1.180	0.150	0.60	{"0.05": 3.5, "0.10": 4}	t
71de8ca8-ba0a-41b4-8fee-935e74ada21a	STD_WHITE	스탠다드 화이트	350	1.180	0.150	0.60	{"0.05": 3.5, "0.10": 4}	t
a5a84110-5816-41cb-844c-eb4579eb37d7	CLEAR	투명	400	1.180	0.150	0.60	{"0.05": 3.8, "0.10": 4.3}	t
719eec74-c6f1-4bbc-b226-52e49acda27c	TOUGH_2000	고강도(Tough)	600	1.140	0.180	0.80	{"0.10": 5}	t
e7be1a13-cf69-4fbf-b2dc-3ab4d2eae07c	DURABLE	내마모·연성(Durable)	650	1.130	0.180	0.80	{"0.10": 5.2}	t
01718223-ce42-430d-9141-561e7b6ea591	FLEXIBLE_80A	연질(Flexible 80A)	750	1.120	0.250	1.00	{"0.10": 6}	t
29757bcb-89e2-4e7c-b035-d89868a47356	HIGH_TEMP	내열(High Temp)	900	1.200	0.150	0.80	{"0.05": 4.5, "0.10": 5}	t
\.


--
-- Data for Name: mesh_analyses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.mesh_analyses (id, analysis_key, analyzer_version, settings_hash, unit, measured_target, repair_status, output_storage_key, preview_storage_key, bbox_x_mm, bbox_y_mm, bbox_z_mm, orientations, volume_mm3, surface_area_mm2, overhang_ratio, is_watertight, is_manifold, has_self_intersection, triangle_count, wall_thickness_p01_mm, min_feature_mm, has_enclosed_cavity, features, embedding, embedding_version, created_at, measurement_status, wall_local_min_mm, pin_split, mesh_errors) FROM stdin;
\.


--
-- Data for Name: model_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.model_jobs (id, public_id, customer_id, kind, source_file_id, interpretation_id, plan, output, status, stage, attempt_id, attempts, lease_until, gpu_output, result, failure, result_file_id, job_deadline_at, created_at, updated_at, finished_at, started_at, source_job_id, demo) FROM stdin;
\.


--
-- Data for Name: notification_documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notification_documents (notification_id, file_name, content, created_at) FROM stdin;
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notifications (id, user_id, order_id, quote_id, channel, template, recipient_email, dedupe_key, status, lease_until, send_token, attempts, last_error, next_attempt_at, created_at, sent_at) FROM stdin;
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (id, item_no, order_id, quote_revision_item_id, file_id, output_mesh_analysis_id, material_code, quantity, layer_height_mm, finish_codes, orientation, requested_due_date, unit_price_krw, quantity_discount_rate, pricing_source, line_fixed_cost_krw, line_total_krw, currency, remake_count, external_ref, acknowledged_warn_rules) FROM stdin;
\.


--
-- Data for Name: order_status_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_status_events (id, order_id, seq, from_status, to_status, applied, not_applied_reason, is_rollback, rollback_item_nos, fault, remake_charge_krw, reason, actor_type, actor_user_id, service_client_id, source, occurred_at, recorded_at, remake_due_date) FROM stdin;
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, order_no, customer_id, quote_id, quote_revision_id, status, status_occurred_at, production_started_at, printing_started_at, remake_count, remake_charge_krw, remake_charge_vat_krw, payment_status, items_total_krw, total_krw, vat_krw, vat_rate, currency, review_flags, lead_time_business_days, created_at, updated_at, dfm_warn_acknowledged_at, recipient_name, recipient_phone, shipping_postal_code, shipping_address1, shipping_address2, shipping_note, shipping_privacy_agreed_at, status_notifications, payment_due_date) FROM stdin;
\.


--
-- Data for Name: outbox_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.outbox_events (id, event_type, aggregate_id, payload, status, publish_attempts, available_at, last_error, created_at, published_at) FROM stdin;
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, order_id, kind, purpose, provider, method, status, amount_krw, currency, provider_ref, memo, confirmed_by, occurred_at, created_at) FROM stdin;
\.


--
-- Data for Name: policy_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.policy_settings (key, value, updated_by, updated_at) FROM stdin;
PRICING	{"vat_rate": 0.1, "margin_rate": 0.35, "nesting_gap_mm": 5, "minimum_order_krw": 20000, "rounding_unit_krw": 100, "quantity_discounts": [{"rate": 1, "min_qty": 1}, {"rate": 0.95, "min_qty": 10}, {"rate": 0.9, "min_qty": 30}, {"rate": 0.85, "min_qty": 50}], "quote_validity_days": 14, "default_machine_code": "SLA_F4", "standard_lead_time_business_days": 5}	\N	2026-12-02 00:28:24.445132+00
RAG	{"top_k": 5, "clamp_max": 1.5, "clamp_min": 0.8, "default_when_no_match": 1}	\N	2026-12-02 00:28:24.445132+00
DFM	{"min_wall_fail_mm": 0.4, "min_feature_warn_mm": 0.3, "overhang_warn_ratio": 0.3}	\N	2026-12-02 00:28:24.445132+00
REVIEW	{"keywords": ["의료", "인체", "임플란트", "식품", "식기", "인증", "성적서", "KC", "하중 보증", "내열 보증", "캐릭터", "로고 복제"], "resin_tank_mm3": 5000000, "item_quantity_gte": 100, "dimension_tolerance": 0.1, "prohibited_keywords": ["총기", "총열", "무기", "탄창"], "quote_total_krw_gte": 3000000, "ai_clarification_max_rounds": 2, "reply_target_business_hours": 8}	\N	2026-12-02 00:28:24.445132+00
CALENDAR	{"holidays": ["2026-10-03", "2026-10-05", "2026-10-09", "2026-12-25", "2027-01-01", "2027-02-06", "2027-02-07", "2027-02-08", "2027-02-09", "2027-03-01", "2027-05-01", "2027-05-03", "2027-05-05", "2027-05-13", "2027-06-06", "2027-07-17", "2027-07-19", "2027-08-15", "2027-08-16", "2027-09-14", "2027-09-15", "2027-09-16", "2027-10-03", "2027-10-04", "2027-10-09", "2027-10-11", "2027-12-25", "2027-12-27"]}	\N	2026-12-02 00:28:24.445132+00
ORDER	{"auto_queue_on_paid": false}	\N	2026-12-02 00:28:24.445132+00
\.


--
-- Data for Name: pricing_policies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pricing_policies (id, version, status, snapshot, change_note, published_by, effective_from) FROM stdin;
506aef56-baf9-49fb-8aa2-ae022a984089	2026.10-dummy-v1	ACTIVE	{"version": "2026.10-dummy-v1", "finishes": [{"code": "BASIC", "name": "기본 후처리(세척·건조·경화)", "active": true, "baseKrw": 2000, "required": true, "krwPerCm2": 0, "pricingType": "PER_ITEM", "leadTimeAddDays": 0, "overhangMultiplier": 1}, {"code": "SUPPORT_REMOVAL", "name": "서포트 제거", "active": true, "baseKrw": 0, "required": true, "krwPerCm2": 15, "pricingType": "PER_SURFACE", "leadTimeAddDays": 0, "overhangMultiplier": 2}, {"code": "SANDING", "name": "표면 연마", "active": true, "baseKrw": 0, "required": false, "krwPerCm2": 40, "pricingType": "PER_SURFACE", "leadTimeAddDays": 1, "overhangMultiplier": 1}, {"code": "PAINTING", "name": "도색(단색)", "active": true, "baseKrw": 0, "required": false, "krwPerCm2": 80, "pricingType": "PER_SURFACE", "leadTimeAddDays": 2, "overhangMultiplier": 1}, {"code": "CLEAR_COAT", "name": "투명 코팅", "active": true, "baseKrw": 0, "required": false, "krwPerCm2": 60, "pricingType": "PER_SURFACE", "leadTimeAddDays": 1, "overhangMultiplier": 1}], "settings": {"DFM": {"min_wall_fail_mm": 0.4, "min_feature_warn_mm": 0.3, "overhang_warn_ratio": 0.3}, "RAG": {"top_k": 5, "clamp_max": 1.5, "clamp_min": 0.8, "default_when_no_match": 1}, "ORDER": {"auto_queue_on_paid": false}, "REVIEW": {"keywords": ["의료", "인체", "임플란트", "식품", "식기", "인증", "성적서", "KC", "하중 보증", "내열 보증", "캐릭터", "로고 복제"], "resin_tank_mm3": 5000000, "item_quantity_gte": 100, "dimension_tolerance": 0.1, "prohibited_keywords": ["총기", "총열", "무기", "탄창"], "quote_total_krw_gte": 3000000, "ai_clarification_max_rounds": 2, "reply_target_business_hours": 8}, "PRICING": {"vat_rate": 0.1, "margin_rate": 0.35, "nesting_gap_mm": 5, "minimum_order_krw": 20000, "rounding_unit_krw": 100, "quantity_discounts": [{"rate": 1, "min_qty": 1}, {"rate": 0.95, "min_qty": 10}, {"rate": 0.9, "min_qty": 30}, {"rate": 0.85, "min_qty": 50}], "quote_validity_days": 14, "default_machine_code": "SLA_F4", "standard_lead_time_business_days": 5}, "CALENDAR": {"holidays": ["2026-10-03", "2026-10-05", "2026-10-09", "2026-12-25", "2027-01-01", "2027-02-06", "2027-02-07", "2027-02-08", "2027-02-09", "2027-03-01", "2027-05-01", "2027-05-03", "2027-05-05", "2027-05-13", "2027-06-06", "2027-07-17", "2027-07-19", "2027-08-15", "2027-08-16", "2027-09-14", "2027-09-15", "2027-09-16", "2027-10-03", "2027-10-04", "2027-10-09", "2027-10-11", "2027-12-25", "2027-12-27"]}}, "materials": [{"code": "STD_GREY", "name": "스탠다드 그레이", "active": true, "minWallMm": 0.6, "densityGCm3": 1.18, "secPerLayer": {"0.05": 3.5, "0.10": 4}, "supportFactor": 0.15, "pricePerCm3Krw": 350, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL", "SANDING", "PAINTING"]}, {"code": "STD_WHITE", "name": "스탠다드 화이트", "active": true, "minWallMm": 0.6, "densityGCm3": 1.18, "secPerLayer": {"0.05": 3.5, "0.10": 4}, "supportFactor": 0.15, "pricePerCm3Krw": 350, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL", "SANDING", "PAINTING"]}, {"code": "CLEAR", "name": "투명", "active": true, "minWallMm": 0.6, "densityGCm3": 1.18, "secPerLayer": {"0.05": 3.8, "0.10": 4.3}, "supportFactor": 0.15, "pricePerCm3Krw": 400, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL", "SANDING", "CLEAR_COAT"]}, {"code": "TOUGH_2000", "name": "고강도(Tough)", "active": true, "minWallMm": 0.8, "densityGCm3": 1.14, "secPerLayer": {"0.10": 5}, "supportFactor": 0.18, "pricePerCm3Krw": 600, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL", "SANDING"]}, {"code": "DURABLE", "name": "내마모·연성(Durable)", "active": true, "minWallMm": 0.8, "densityGCm3": 1.13, "secPerLayer": {"0.10": 5.2}, "supportFactor": 0.18, "pricePerCm3Krw": 650, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL"]}, {"code": "FLEXIBLE_80A", "name": "연질(Flexible 80A)", "active": true, "minWallMm": 1, "densityGCm3": 1.12, "secPerLayer": {"0.10": 6}, "supportFactor": 0.25, "pricePerCm3Krw": 750, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL"]}, {"code": "HIGH_TEMP", "name": "내열(High Temp)", "active": true, "minWallMm": 0.8, "densityGCm3": 1.2, "secPerLayer": {"0.05": 4.5, "0.10": 5}, "supportFactor": 0.15, "pricePerCm3Krw": 900, "finishesAllowed": ["BASIC", "SUPPORT_REMOVAL", "SANDING"]}], "machineProfiles": [{"code": "SLA_F4", "name": "SLA 레진 프린터 (Form 4급)", "active": true, "buildXMm": 200, "buildYMm": 125, "buildZMm": 210, "setupSeconds": 600, "hourlyRateKrw": 12000, "layerHeightsMm": [0.05, 0.1], "defaultLayerHeightMm": 0.1}]}	더미 정책 파일 가져오기	\N	2026-10-11 15:00:00+00
\.


--
-- Data for Name: print_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.print_history (id, history_no, printed_date, shape_ref, material_code, layer_height_mm, quantity, predicted_print_seconds, actual_print_seconds, predicted_material_mm3, actual_material_mm3, defect, defect_type, reprinted, features, embedding, embedding_version) FROM stdin;
\.


--
-- Data for Name: quote_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.quote_items (id, quote_id, item_no, file_id, material_code, quantity, finish_codes, layer_height_mm, requested_material_text, requested_finish_text, draft_options, added_at, removed_at) FROM stdin;
\.


--
-- Data for Name: quote_revision_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.quote_revision_items (id, quote_revision_id, quote_id, quote_item_id, item_no, file_id, calc_status, pricing_source, mesh_analysis_id, output_mesh_analysis_id, material_code, requested_material_text, requested_finish_text, quantity, finish_codes, layer_height_mm, orientation, material_cost_krw, machine_cost_krw, finish_cost_krw, line_fixed_cost_krw, rag_time_factor, rag_material_factor, cost_krw, margin_rate, margin_krw, unit_price_krw, quantity_discount_rate, line_total_krw, lead_time_business_days, dfm_verdict, breakdown) FROM stdin;
\.


--
-- Data for Name: quote_revisions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.quote_revisions (id, quote_id, revision_no, pricing_policy_id, machine_profile_code, embedding_version, created_by_type, created_by, change_reason, requested_due_date, items_total_krw, total_krw, vat_rate, vat_krw, currency, lead_time_business_days, dfm_verdict, created_at) FROM stdin;
\.


--
-- Data for Name: quotes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.quotes (id, quote_no, customer_id, guest_session_id, status, request_text, spec_file_id, customer_note, requested_due_date, needs_review, source_order_id, current_revision_no, expires_at, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: rag_matches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rag_matches (id, quote_revision_item_id, print_history_id, rank, similarity, time_ratio, material_ratio, excluded) FROM stdin;
\.


--
-- Data for Name: rate_limit_counters; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rate_limit_counters (counter_key, window_started_at, count) FROM stdin;
\.


--
-- Data for Name: refresh_families; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_families (id, user_id, created_at, revoked_at, remember_me) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_tokens (id, user_id, family_id, token_version, token_hash, expires_at, used_at, grace_used_at, revoked_at) FROM stdin;
\.


--
-- Data for Name: review_tasks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.review_tasks (id, public_id, quote_id, quote_revision_id, status, reasons, assignee_id, resolution_note, rejection_reason, expected_reply_at, resolved_by, resolved_at, created_at) FROM stdin;
\.


--
-- Data for Name: service_clients; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_clients (id, public_id, name, token_hash, scopes, revoked_at) FROM stdin;
\.


--
-- Data for Name: uploaded_files; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.uploaded_files (id, public_id, owner_id, guest_session_id, kind, format, original_name, upload_key, storage_key, size_bytes, sha256, unit, status, reject_reason, current_analysis_job_id, created_at, deleted_at, purged_at) FROM stdin;
\.


--
-- Data for Name: user_addresses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_addresses (id, public_id, user_id, label, recipient_name, recipient_phone, postal_code, address1, address2, note, is_default, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_consents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_consents (id, user_id, kind, version, agreed_at) FROM stdin;
\.


--
-- Data for Name: user_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_tokens (id, user_id, purpose, token_hash, expires_at, created_at, used_at, revoked_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, public_id, email, password_hash, name, phone, role, status, token_version, created_at, deleted_at) FROM stdin;
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 35, true);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: ai_call_logs ai_call_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_call_logs
    ADD CONSTRAINT ai_call_logs_pkey PRIMARY KEY (id);


--
-- Name: analysis_jobs analysis_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_jobs
    ADD CONSTRAINT analysis_jobs_pkey PRIMARY KEY (id);


--
-- Name: daily_sequences daily_sequences_prefix_biz_date_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_sequences
    ADD CONSTRAINT daily_sequences_prefix_biz_date_pk PRIMARY KEY (prefix, biz_date);


--
-- Name: dfm_results dfm_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dfm_results
    ADD CONSTRAINT dfm_results_pkey PRIMARY KEY (id);


--
-- Name: exhibits exhibits_number_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exhibits
    ADD CONSTRAINT exhibits_number_unique UNIQUE (number);


--
-- Name: exhibits exhibits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exhibits
    ADD CONSTRAINT exhibits_pkey PRIMARY KEY (id);


--
-- Name: exhibits exhibits_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exhibits
    ADD CONSTRAINT "exhibits_publicId_unique" UNIQUE (public_id);


--
-- Name: finishes finishes_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finishes
    ADD CONSTRAINT finishes_code_unique UNIQUE (code);


--
-- Name: finishes finishes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finishes
    ADD CONSTRAINT finishes_pkey PRIMARY KEY (id);


--
-- Name: guest_sessions guest_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_sessions
    ADD CONSTRAINT guest_sessions_pkey PRIMARY KEY (id);


--
-- Name: guest_sessions guest_sessions_tokenHash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_sessions
    ADD CONSTRAINT "guest_sessions_tokenHash_unique" UNIQUE (token_hash);


--
-- Name: idempotency_keys idempotency_keys_scope_type_scope_id_key_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_scope_type_scope_id_key_pk PRIMARY KEY (scope_type, scope_id, key);


--
-- Name: login_attempts login_attempts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_attempts
    ADD CONSTRAINT login_attempts_pkey PRIMARY KEY (subject_key);


--
-- Name: machine_profiles machine_profiles_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.machine_profiles
    ADD CONSTRAINT machine_profiles_code_unique UNIQUE (code);


--
-- Name: machine_profiles machine_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.machine_profiles
    ADD CONSTRAINT machine_profiles_pkey PRIMARY KEY (id);


--
-- Name: master_mode_settings master_mode_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.master_mode_settings
    ADD CONSTRAINT master_mode_settings_pkey PRIMARY KEY (id);


--
-- Name: material_finishes material_finishes_material_id_finish_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_finishes
    ADD CONSTRAINT material_finishes_material_id_finish_id_pk PRIMARY KEY (material_id, finish_id);


--
-- Name: materials materials_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_code_unique UNIQUE (code);


--
-- Name: materials materials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_pkey PRIMARY KEY (id);


--
-- Name: mesh_analyses mesh_analyses_analysisKey_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mesh_analyses
    ADD CONSTRAINT "mesh_analyses_analysisKey_unique" UNIQUE (analysis_key);


--
-- Name: mesh_analyses mesh_analyses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mesh_analyses
    ADD CONSTRAINT mesh_analyses_pkey PRIMARY KEY (id);


--
-- Name: model_jobs model_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT model_jobs_pkey PRIMARY KEY (id);


--
-- Name: model_jobs model_jobs_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT "model_jobs_publicId_unique" UNIQUE (public_id);


--
-- Name: notification_documents notification_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_documents
    ADD CONSTRAINT notification_documents_pkey PRIMARY KEY (notification_id);


--
-- Name: notifications notifications_dedupeKey_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT "notifications_dedupeKey_unique" UNIQUE (dedupe_key);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_itemNo_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT "order_items_itemNo_unique" UNIQUE (item_no);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: order_status_events order_status_events_order_seq_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_events
    ADD CONSTRAINT order_status_events_order_seq_uq UNIQUE (order_id, seq);


--
-- Name: order_status_events order_status_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_events
    ADD CONSTRAINT order_status_events_pkey PRIMARY KEY (id);


--
-- Name: orders orders_orderNo_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT "orders_orderNo_unique" UNIQUE (order_no);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: orders orders_quoteId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT "orders_quoteId_unique" UNIQUE (quote_id);


--
-- Name: outbox_events outbox_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outbox_events
    ADD CONSTRAINT outbox_events_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: policy_settings policy_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.policy_settings
    ADD CONSTRAINT policy_settings_pkey PRIMARY KEY (key);


--
-- Name: pricing_policies pricing_policies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pricing_policies
    ADD CONSTRAINT pricing_policies_pkey PRIMARY KEY (id);


--
-- Name: pricing_policies pricing_policies_version_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pricing_policies
    ADD CONSTRAINT pricing_policies_version_unique UNIQUE (version);


--
-- Name: print_history print_history_historyNo_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.print_history
    ADD CONSTRAINT "print_history_historyNo_unique" UNIQUE (history_no);


--
-- Name: print_history print_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.print_history
    ADD CONSTRAINT print_history_pkey PRIMARY KEY (id);


--
-- Name: quote_items quote_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_pkey PRIMARY KEY (id);


--
-- Name: quote_items quote_items_quote_id_id_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_quote_id_id_uq UNIQUE (quote_id, id);


--
-- Name: quote_items quote_items_quote_item_no_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_quote_item_no_uq UNIQUE (quote_id, item_no);


--
-- Name: quote_revision_items quote_revision_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_pkey PRIMARY KEY (id);


--
-- Name: quote_revision_items quote_revision_items_rev_item_no_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_rev_item_no_uq UNIQUE (quote_revision_id, item_no);


--
-- Name: quote_revisions quote_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_pkey PRIMARY KEY (id);


--
-- Name: quote_revisions quote_revisions_quote_id_id_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_quote_id_id_uq UNIQUE (quote_id, id);


--
-- Name: quote_revisions quote_revisions_quote_rev_no_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_quote_rev_no_uq UNIQUE (quote_id, revision_no);


--
-- Name: quotes quotes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_pkey PRIMARY KEY (id);


--
-- Name: quotes quotes_quoteNo_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT "quotes_quoteNo_unique" UNIQUE (quote_no);


--
-- Name: rag_matches rag_matches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_matches
    ADD CONSTRAINT rag_matches_pkey PRIMARY KEY (id);


--
-- Name: rate_limit_counters rate_limit_counters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rate_limit_counters
    ADD CONSTRAINT rate_limit_counters_pkey PRIMARY KEY (counter_key);


--
-- Name: refresh_families refresh_families_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_families
    ADD CONSTRAINT refresh_families_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_tokenHash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "refresh_tokens_tokenHash_unique" UNIQUE (token_hash);


--
-- Name: review_tasks review_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT review_tasks_pkey PRIMARY KEY (id);


--
-- Name: review_tasks review_tasks_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT "review_tasks_publicId_unique" UNIQUE (public_id);


--
-- Name: service_clients service_clients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_clients
    ADD CONSTRAINT service_clients_pkey PRIMARY KEY (id);


--
-- Name: service_clients service_clients_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_clients
    ADD CONSTRAINT "service_clients_publicId_unique" UNIQUE (public_id);


--
-- Name: service_clients service_clients_tokenHash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_clients
    ADD CONSTRAINT "service_clients_tokenHash_unique" UNIQUE (token_hash);


--
-- Name: uploaded_files uploaded_files_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_files
    ADD CONSTRAINT uploaded_files_pkey PRIMARY KEY (id);


--
-- Name: uploaded_files uploaded_files_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_files
    ADD CONSTRAINT "uploaded_files_publicId_unique" UNIQUE (public_id);


--
-- Name: user_addresses user_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT user_addresses_pkey PRIMARY KEY (id);


--
-- Name: user_addresses user_addresses_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT "user_addresses_publicId_unique" UNIQUE (public_id);


--
-- Name: user_consents user_consents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_consents
    ADD CONSTRAINT user_consents_pkey PRIMARY KEY (id);


--
-- Name: user_tokens user_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT user_tokens_pkey PRIMARY KEY (id);


--
-- Name: user_tokens user_tokens_tokenHash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT "user_tokens_tokenHash_unique" UNIQUE (token_hash);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_publicId_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "users_publicId_unique" UNIQUE (public_id);


--
-- Name: analysis_jobs_active_file_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX analysis_jobs_active_file_uq ON public.analysis_jobs USING btree (file_id) WHERE (status = ANY (ARRAY['QUEUED'::public.analysis_job_status, 'RUNNING'::public.analysis_job_status]));


--
-- Name: model_jobs_active_customer_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX model_jobs_active_customer_uq ON public.model_jobs USING btree (customer_id) WHERE (status <> ALL (ARRAY['SUCCEEDED'::public.model_job_status, 'FAILED'::public.model_job_status, 'CANCELED'::public.model_job_status]));


--
-- Name: model_jobs_customer_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_jobs_customer_created_idx ON public.model_jobs USING btree (customer_id, created_at);


--
-- Name: model_jobs_waiting_gpu_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_jobs_waiting_gpu_idx ON public.model_jobs USING btree (created_at) WHERE (status = 'WAITING_GPU'::public.model_job_status);


--
-- Name: notification_documents_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notification_documents_created_at_idx ON public.notification_documents USING btree (created_at);


--
-- Name: notifications_due_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notifications_due_idx ON public.notifications USING btree (created_at, id) WHERE (status = ANY (ARRAY['PENDING'::public.notification_status, 'SENDING'::public.notification_status]));


--
-- Name: order_items_order_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_items_order_id_idx ON public.order_items USING btree (order_id);


--
-- Name: orders_customer_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_customer_id_idx ON public.orders USING btree (customer_id);


--
-- Name: outbox_events_pending_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX outbox_events_pending_idx ON public.outbox_events USING btree (available_at) WHERE (status = 'PENDING'::public.outbox_status);


--
-- Name: pricing_policies_active_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX pricing_policies_active_uq ON public.pricing_policies USING btree (status) WHERE (status = 'ACTIVE'::public.policy_status);


--
-- Name: quotes_spec_file_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX quotes_spec_file_uq ON public.quotes USING btree (spec_file_id) WHERE (spec_file_id IS NOT NULL);


--
-- Name: review_tasks_open_quote_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX review_tasks_open_quote_uq ON public.review_tasks USING btree (quote_id) WHERE (status = 'OPEN'::public.review_task_status);


--
-- Name: uploaded_files_purge_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX uploaded_files_purge_idx ON public.uploaded_files USING btree (deleted_at) WHERE ((deleted_at IS NOT NULL) AND (purged_at IS NULL));


--
-- Name: user_addresses_default_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX user_addresses_default_uq ON public.user_addresses USING btree (user_id) WHERE is_default;


--
-- Name: user_addresses_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_addresses_user_idx ON public.user_addresses USING btree (user_id);


--
-- Name: user_consents_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_consents_user_idx ON public.user_consents USING btree (user_id);


--
-- Name: users_email_prefix_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_email_prefix_idx ON public.users USING btree (email varchar_pattern_ops);


--
-- Name: order_status_events order_status_events_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER order_status_events_append_only BEFORE DELETE OR UPDATE ON public.order_status_events FOR EACH ROW EXECUTE FUNCTION public.reject_order_status_event_change();


--
-- Name: ai_call_logs ai_call_logs_input_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_call_logs
    ADD CONSTRAINT ai_call_logs_input_file_id_uploaded_files_id_fk FOREIGN KEY (input_file_id) REFERENCES public.uploaded_files(id);


--
-- Name: ai_call_logs ai_call_logs_mesh_analysis_id_mesh_analyses_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_call_logs
    ADD CONSTRAINT ai_call_logs_mesh_analysis_id_mesh_analyses_id_fk FOREIGN KEY (mesh_analysis_id) REFERENCES public.mesh_analyses(id);


--
-- Name: ai_call_logs ai_call_logs_print_history_id_print_history_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_call_logs
    ADD CONSTRAINT ai_call_logs_print_history_id_print_history_id_fk FOREIGN KEY (print_history_id) REFERENCES public.print_history(id);


--
-- Name: ai_call_logs ai_call_logs_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_call_logs
    ADD CONSTRAINT ai_call_logs_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: analysis_jobs analysis_jobs_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_jobs
    ADD CONSTRAINT analysis_jobs_file_id_uploaded_files_id_fk FOREIGN KEY (file_id) REFERENCES public.uploaded_files(id);


--
-- Name: analysis_jobs analysis_jobs_mesh_analysis_id_mesh_analyses_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_jobs
    ADD CONSTRAINT analysis_jobs_mesh_analysis_id_mesh_analyses_id_fk FOREIGN KEY (mesh_analysis_id) REFERENCES public.mesh_analyses(id);


--
-- Name: dfm_results dfm_results_quote_revision_item_id_quote_revision_items_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dfm_results
    ADD CONSTRAINT dfm_results_quote_revision_item_id_quote_revision_items_id_fk FOREIGN KEY (quote_revision_item_id) REFERENCES public.quote_revision_items(id);


--
-- Name: guest_sessions guest_sessions_claimed_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_sessions
    ADD CONSTRAINT guest_sessions_claimed_by_users_id_fk FOREIGN KEY (claimed_by) REFERENCES public.users(id);


--
-- Name: master_mode_settings master_mode_settings_source_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.master_mode_settings
    ADD CONSTRAINT master_mode_settings_source_file_id_uploaded_files_id_fk FOREIGN KEY (source_file_id) REFERENCES public.uploaded_files(id);


--
-- Name: master_mode_settings master_mode_settings_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.master_mode_settings
    ADD CONSTRAINT master_mode_settings_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: material_finishes material_finishes_finish_id_finishes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_finishes
    ADD CONSTRAINT material_finishes_finish_id_finishes_id_fk FOREIGN KEY (finish_id) REFERENCES public.finishes(id);


--
-- Name: material_finishes material_finishes_material_id_materials_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_finishes
    ADD CONSTRAINT material_finishes_material_id_materials_id_fk FOREIGN KEY (material_id) REFERENCES public.materials(id);


--
-- Name: model_jobs model_jobs_customer_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT model_jobs_customer_id_users_id_fk FOREIGN KEY (customer_id) REFERENCES public.users(id);


--
-- Name: model_jobs model_jobs_result_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT model_jobs_result_file_id_uploaded_files_id_fk FOREIGN KEY (result_file_id) REFERENCES public.uploaded_files(id);


--
-- Name: model_jobs model_jobs_source_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT model_jobs_source_file_id_uploaded_files_id_fk FOREIGN KEY (source_file_id) REFERENCES public.uploaded_files(id);


--
-- Name: model_jobs model_jobs_source_job_id_model_jobs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_jobs
    ADD CONSTRAINT model_jobs_source_job_id_model_jobs_id_fk FOREIGN KEY (source_job_id) REFERENCES public.model_jobs(id);


--
-- Name: notification_documents notification_documents_notification_id_notifications_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_documents
    ADD CONSTRAINT notification_documents_notification_id_notifications_id_fk FOREIGN KEY (notification_id) REFERENCES public.notifications(id) ON DELETE CASCADE;


--
-- Name: notifications notifications_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: notifications notifications_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: notifications notifications_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: order_items order_items_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_file_id_uploaded_files_id_fk FOREIGN KEY (file_id) REFERENCES public.uploaded_files(id);


--
-- Name: order_items order_items_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: order_items order_items_output_mesh_analysis_id_mesh_analyses_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_output_mesh_analysis_id_mesh_analyses_id_fk FOREIGN KEY (output_mesh_analysis_id) REFERENCES public.mesh_analyses(id);


--
-- Name: order_items order_items_quote_revision_item_id_quote_revision_items_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_quote_revision_item_id_quote_revision_items_id_fk FOREIGN KEY (quote_revision_item_id) REFERENCES public.quote_revision_items(id);


--
-- Name: order_status_events order_status_events_actor_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_events
    ADD CONSTRAINT order_status_events_actor_user_id_users_id_fk FOREIGN KEY (actor_user_id) REFERENCES public.users(id);


--
-- Name: order_status_events order_status_events_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_events
    ADD CONSTRAINT order_status_events_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: order_status_events order_status_events_service_client_id_service_clients_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_events
    ADD CONSTRAINT order_status_events_service_client_id_service_clients_id_fk FOREIGN KEY (service_client_id) REFERENCES public.service_clients(id);


--
-- Name: orders orders_customer_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_customer_id_users_id_fk FOREIGN KEY (customer_id) REFERENCES public.users(id);


--
-- Name: orders orders_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: orders orders_quote_revision_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_quote_revision_fk FOREIGN KEY (quote_id, quote_revision_id) REFERENCES public.quote_revisions(quote_id, id);


--
-- Name: payments payments_confirmed_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_confirmed_by_users_id_fk FOREIGN KEY (confirmed_by) REFERENCES public.users(id);


--
-- Name: payments payments_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: policy_settings policy_settings_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.policy_settings
    ADD CONSTRAINT policy_settings_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: pricing_policies pricing_policies_published_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pricing_policies
    ADD CONSTRAINT pricing_policies_published_by_users_id_fk FOREIGN KEY (published_by) REFERENCES public.users(id);


--
-- Name: quote_items quote_items_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_file_id_uploaded_files_id_fk FOREIGN KEY (file_id) REFERENCES public.uploaded_files(id);


--
-- Name: quote_items quote_items_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: quote_revision_items quote_revision_items_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_file_id_uploaded_files_id_fk FOREIGN KEY (file_id) REFERENCES public.uploaded_files(id);


--
-- Name: quote_revision_items quote_revision_items_mesh_analysis_id_mesh_analyses_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_mesh_analysis_id_mesh_analyses_id_fk FOREIGN KEY (mesh_analysis_id) REFERENCES public.mesh_analyses(id);


--
-- Name: quote_revision_items quote_revision_items_output_mesh_analysis_id_mesh_analyses_id_f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_output_mesh_analysis_id_mesh_analyses_id_f FOREIGN KEY (output_mesh_analysis_id) REFERENCES public.mesh_analyses(id);


--
-- Name: quote_revision_items quote_revision_items_quote_item_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_quote_item_fk FOREIGN KEY (quote_id, quote_item_id) REFERENCES public.quote_items(quote_id, id);


--
-- Name: quote_revision_items quote_revision_items_quote_revision_id_quote_revisions_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revision_items
    ADD CONSTRAINT quote_revision_items_quote_revision_id_quote_revisions_id_fk FOREIGN KEY (quote_revision_id) REFERENCES public.quote_revisions(id);


--
-- Name: quote_revisions quote_revisions_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: quote_revisions quote_revisions_pricing_policy_id_pricing_policies_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_pricing_policy_id_pricing_policies_id_fk FOREIGN KEY (pricing_policy_id) REFERENCES public.pricing_policies(id);


--
-- Name: quote_revisions quote_revisions_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_revisions
    ADD CONSTRAINT quote_revisions_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: quotes quotes_customer_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_customer_id_users_id_fk FOREIGN KEY (customer_id) REFERENCES public.users(id);


--
-- Name: quotes quotes_guest_session_id_guest_sessions_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_guest_session_id_guest_sessions_id_fk FOREIGN KEY (guest_session_id) REFERENCES public.guest_sessions(id);


--
-- Name: quotes quotes_source_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_source_order_id_orders_id_fk FOREIGN KEY (source_order_id) REFERENCES public.orders(id);


--
-- Name: quotes quotes_spec_file_id_uploaded_files_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_spec_file_id_uploaded_files_id_fk FOREIGN KEY (spec_file_id) REFERENCES public.uploaded_files(id);


--
-- Name: rag_matches rag_matches_print_history_id_print_history_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_matches
    ADD CONSTRAINT rag_matches_print_history_id_print_history_id_fk FOREIGN KEY (print_history_id) REFERENCES public.print_history(id);


--
-- Name: rag_matches rag_matches_quote_revision_item_id_quote_revision_items_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_matches
    ADD CONSTRAINT rag_matches_quote_revision_item_id_quote_revision_items_id_fk FOREIGN KEY (quote_revision_item_id) REFERENCES public.quote_revision_items(id);


--
-- Name: refresh_families refresh_families_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_families
    ADD CONSTRAINT refresh_families_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: refresh_tokens refresh_tokens_family_id_refresh_families_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_family_id_refresh_families_id_fk FOREIGN KEY (family_id) REFERENCES public.refresh_families(id);


--
-- Name: refresh_tokens refresh_tokens_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: review_tasks review_tasks_assignee_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT review_tasks_assignee_id_users_id_fk FOREIGN KEY (assignee_id) REFERENCES public.users(id);


--
-- Name: review_tasks review_tasks_quote_id_quotes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT review_tasks_quote_id_quotes_id_fk FOREIGN KEY (quote_id) REFERENCES public.quotes(id);


--
-- Name: review_tasks review_tasks_quote_revision_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT review_tasks_quote_revision_fk FOREIGN KEY (quote_id, quote_revision_id) REFERENCES public.quote_revisions(quote_id, id);


--
-- Name: review_tasks review_tasks_resolved_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_tasks
    ADD CONSTRAINT review_tasks_resolved_by_users_id_fk FOREIGN KEY (resolved_by) REFERENCES public.users(id);


--
-- Name: uploaded_files uploaded_files_current_analysis_job_id_analysis_jobs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_files
    ADD CONSTRAINT uploaded_files_current_analysis_job_id_analysis_jobs_id_fk FOREIGN KEY (current_analysis_job_id) REFERENCES public.analysis_jobs(id);


--
-- Name: uploaded_files uploaded_files_guest_session_id_guest_sessions_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_files
    ADD CONSTRAINT uploaded_files_guest_session_id_guest_sessions_id_fk FOREIGN KEY (guest_session_id) REFERENCES public.guest_sessions(id);


--
-- Name: uploaded_files uploaded_files_owner_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_files
    ADD CONSTRAINT uploaded_files_owner_id_users_id_fk FOREIGN KEY (owner_id) REFERENCES public.users(id);


--
-- Name: user_addresses user_addresses_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT user_addresses_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_consents user_consents_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_consents
    ADD CONSTRAINT user_consents_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_tokens user_tokens_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT user_tokens_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: SCHEMA stats; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA stats TO orinu_stats_reader;


--
-- Name: FUNCTION row_too_large(); Type: ACL; Schema: stats; Owner: -
--

REVOKE ALL ON FUNCTION stats.row_too_large() FROM PUBLIC;
GRANT ALL ON FUNCTION stats.row_too_large() TO orinu_stats_reader;


--
-- Name: TABLE order_items; Type: ACL; Schema: stats; Owner: -
--

GRANT SELECT ON TABLE stats.order_items TO orinu_stats_reader;


--
-- Name: TABLE orders; Type: ACL; Schema: stats; Owner: -
--

GRANT SELECT ON TABLE stats.orders TO orinu_stats_reader;


--
-- Name: TABLE quotes; Type: ACL; Schema: stats; Owner: -
--

GRANT SELECT ON TABLE stats.quotes TO orinu_stats_reader;


--
-- Name: TABLE revenue; Type: ACL; Schema: stats; Owner: -
--

GRANT SELECT ON TABLE stats.revenue TO orinu_stats_reader;


--
-- PostgreSQL database dump complete
--

\unrestrict NgUUTXnCKX1PZYEca9Fhbccu30ef2De9bgzge94hUbfCUDdpstMGboz6Vbwd2M6

