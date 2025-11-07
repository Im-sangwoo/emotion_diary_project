--
-- PostgreSQL database dump
--

\restrict xYIeb9NZTWxOLd3EJ0myY0MpEussc31RgG6MmpWJatALqYPJCRZCKEmVM04DrQT

-- Dumped from database version 17.5 (6bc9ef8)
-- Dumped by pg_dump version 18.0

-- Started on 2025-11-04 20:53:48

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 220 (class 1259 OID 40976)
-- Name: diaries; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.diaries (
    id integer NOT NULL,
    user_id integer NOT NULL,
    title character varying(200) NOT NULL,
    content text NOT NULL,
    emotions jsonb,
    score jsonb,
    primary_emotion character varying(50),
    ai_feedback text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.diaries OWNER TO neondb_owner;

--
-- TOC entry 221 (class 1259 OID 40990)
-- Name: diaries_emotion_ordered; Type: VIEW; Schema: public; Owner: neondb_owner
--

CREATE VIEW public.diaries_emotion_ordered AS
 SELECT id,
    user_id,
    title,
    content,
    emotions,
    score,
    primary_emotion,
    ai_feedback,
    created_at
   FROM public.diaries
  ORDER BY
        CASE primary_emotion
            WHEN 'happiness'::text THEN 1
            WHEN 'sadness'::text THEN 2
            WHEN 'anger'::text THEN 3
            WHEN 'fear'::text THEN 4
            WHEN 'surprise'::text THEN 5
            ELSE 99
        END, id;


ALTER VIEW public.diaries_emotion_ordered OWNER TO neondb_owner;

--
-- TOC entry 219 (class 1259 OID 40975)
-- Name: diaries_id_seq; Type: SEQUENCE; Schema: public; Owner: neondb_owner
--

CREATE SEQUENCE public.diaries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.diaries_id_seq OWNER TO neondb_owner;

--
-- TOC entry 3360 (class 0 OID 0)
-- Dependencies: 219
-- Name: diaries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: neondb_owner
--

ALTER SEQUENCE public.diaries_id_seq OWNED BY public.diaries.id;


--
-- TOC entry 218 (class 1259 OID 32769)
-- Name: users; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    profile_image text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_login timestamp with time zone
);


ALTER TABLE public.users OWNER TO neondb_owner;

--
-- TOC entry 217 (class 1259 OID 32768)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: neondb_owner
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO neondb_owner;

--
-- TOC entry 3361 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: neondb_owner
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 3198 (class 2604 OID 40979)
-- Name: diaries id; Type: DEFAULT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.diaries ALTER COLUMN id SET DEFAULT nextval('public.diaries_id_seq'::regclass);


--
-- TOC entry 3196 (class 2604 OID 32772)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 3354 (class 0 OID 40976)
-- Dependencies: 220
-- Data for Name: diaries; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.diaries (id, user_id, title, content, emotions, score, primary_emotion, ai_feedback, created_at) FROM stdin;
1	1	첫 번째 일기	오늘은 행복했다.	{"fear": 0.0, "anger": 0.0, "sadness": 0.1, "surprise": 0.0, "happiness": 0.9}	{"score": 85}	happy	긍정적인 하루였네요!	2025-11-04 11:33:01.066879+00
\.


--
-- TOC entry 3352 (class 0 OID 32769)
-- Dependencies: 218
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.users (id, name, email, profile_image, created_at, last_login) FROM stdin;
1	강민국	rr020718@naver.com	\N	2025-11-04 11:13:35.709106+00	\N
\.


--
-- TOC entry 3362 (class 0 OID 0)
-- Dependencies: 219
-- Name: diaries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: neondb_owner
--

SELECT pg_catalog.setval('public.diaries_id_seq', 1, true);


--
-- TOC entry 3363 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: neondb_owner
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- TOC entry 3203 (class 2606 OID 40984)
-- Name: diaries diaries_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.diaries
    ADD CONSTRAINT diaries_pkey PRIMARY KEY (id);


--
-- TOC entry 3201 (class 2606 OID 32777)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 3204 (class 2606 OID 40985)
-- Name: diaries fk_diaries_users; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.diaries
    ADD CONSTRAINT fk_diaries_users FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 2054 (class 826 OID 16394)
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO neon_superuser WITH GRANT OPTION;


--
-- TOC entry 2053 (class 826 OID 16393)
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON TABLES TO neon_superuser WITH GRANT OPTION;


-- Completed on 2025-11-04 20:53:55

--
-- PostgreSQL database dump complete
--

\unrestrict xYIeb9NZTWxOLd3EJ0myY0MpEussc31RgG6MmpWJatALqYPJCRZCKEmVM04DrQT

