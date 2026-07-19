-- 1. Correct standard spatial index syntax
CREATE INDEX IF NOT EXISTS idx_reports_spatial_location 
ON reports USING GIST(location);

-- 2. Create the fixed RPC function
CREATE OR REPLACE FUNCTION get_map_reports(
  p_min_lng double precision DEFAULT NULL,
  p_min_lat double precision DEFAULT NULL,
  p_max_lng double precision DEFAULT NULL,
  p_max_lat double precision DEFAULT NULL
)
RETURNS TABLE (
  report_id uuid,
  title text,
  description text,
  category text,
  longitude double precision,
  latitude double precision,
  image_url text,
  status text,
  created_at timestamptz,
  marker_color_hex text,
  icon_identifier text,
  priority_score integer,
  auto_expire_at timestamptz,
  duplicate_threshold_meters integer,
  cluster_parent_id uuid, -- Keeping standard column layout
  map_tooltip_title text,
  status_label text
)
LANGUAGE plpgsql STABLE
AS $$
#variable_conflict use_column
BEGIN
  RETURN QUERY
  WITH ttl_config(cat, ttl) AS (VALUES
    ('Flooding'::text, interval '48 hours'),
    ('Broken Streetlight'::text, interval '30 days'),
    ('Graffiti'::text, interval '14 days'),
    ('Pothole'::text, interval '45 days'),
    ('Illegal Dumping'::text, interval '7 days'),
    ('Damaged Sign'::text, interval '30 days'),
    ('Fallen Tree'::text, interval '30 days'),
    ('Broken Sidewalk'::text, interval '30 days'),
    ('Other'::text, interval '30 days')
  ),
  priority_config(cat, score) AS (VALUES
    ('Flooding'::text, 5),
    ('Illegal Dumping'::text, 5),
    ('Pothole'::text, 4),
    ('Fallen Tree'::text, 4),
    ('Broken Streetlight'::text, 3),
    ('Broken Sidewalk'::text, 3),
    ('Damaged Sign'::text, 3),
    ('Graffiti'::text, 2),
    ('Other'::text, 1)
  ),
  icon_config(cat, icon) AS (VALUES
    ('Flooding'::text, 'water_drop'::text),
    ('Broken Streetlight'::text, 'lightbulb_outline'::text),
    ('Graffiti'::text, 'brush'::text),
    ('Pothole'::text, 'construction'::text),
    ('Illegal Dumping'::text, 'delete'::text),
    ('Fallen Tree'::text, 'park'::text),
    ('Broken Sidewalk'::text, 'construction'::text),
    ('Damaged Sign'::text, 'warning'::text),
    ('Other'::text, 'report'::text)
  ),
  active_reports AS (
    SELECT
      r.id, r.title, r.description, r.category,
      ST_X(r.location::geometry) AS lng,
      ST_Y(r.location::geometry) AS lat,
      r.image_url, r.status, r.created_at, r.location,
      COALESCE(t.ttl, interval '30 days') AS report_ttl
    FROM reports r
    LEFT JOIN ttl_config t ON t.cat = r.category
    WHERE r.created_at + COALESCE(t.ttl, interval '30 days') > now()
      AND (
        p_min_lng IS NULL
        OR r.location && ST_MakeEnvelope(p_min_lng, p_min_lat, p_max_lng, p_max_lat, 4326)
      )
  ),
  clustered AS (
    SELECT a.*,
      ST_ClusterDBScan(a.location::geometry, eps := 0.000135, minpoints := 2)
      OVER(PARTITION BY a.category) AS cluster_group_id
    FROM active_reports a
  ),
  parent_mapping AS (
    -- Efficiently finds the oldest report in each cluster to act as the parent
    SELECT DISTINCT ON (cluster_group_id, category)
      cluster_group_id,
      category,
      id AS parent_id
    FROM clustered
    WHERE cluster_group_id IS NOT NULL
    ORDER BY cluster_group_id, category, created_at ASC
  )
  SELECT
    c.id AS report_id,
    c.title,
    c.description,
    c.category,
    c.lng AS longitude,
    c.lat AS latitude,
    c.image_url,
    c.status,
    c.created_at,
    CASE c.status
      WHEN 'open' THEN '#FF0000'
      WHEN 'in_progress' THEN '#FFD700'
      WHEN 'resolved' THEN '#008000'
      ELSE '#808080'
    END AS marker_color_hex,
    COALESCE(ic.icon, 'report') AS icon_identifier,
    COALESCE(pc.score, 1) AS priority_score,
    c.created_at + c.report_ttl AS auto_expire_at,
    15 AS duplicate_threshold_meters,
    pm.parent_id AS cluster_parent_id,
    c.category || ': ' || LEFT(c.title, 40) AS map_tooltip_title,
    CASE c.status
      WHEN 'open' THEN 'Open'
      WHEN 'in_progress' THEN 'In Progress'
      WHEN 'resolved' THEN 'Resolved'
      ELSE initcap(c.status)
    END AS status_label
  FROM clustered c
  LEFT JOIN parent_mapping pm ON pm.cluster_group_id = c.cluster_group_id AND pm.category = c.category
  LEFT JOIN priority_config pc ON pc.cat = c.category
  LEFT JOIN icon_config ic ON ic.cat = c.category
  ORDER BY pc.score DESC NULLS LAST, c.created_at DESC;
END;
$$;
