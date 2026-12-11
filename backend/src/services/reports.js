const { absUrl } = require('../utils');

const REPORT_SELECT = `
  SELECT r.id, r.place_id, r.facility_id, r.facility_type, r.problem, r.description, r.photo_url,
         r.status, r.admin_note, r.created_at, p.name AS place_name, u.name AS user_name
    FROM reports r
    JOIN places p ON p.id = r.place_id
    JOIN users  u ON u.id = r.user_id`;

const reportJson = (req, r) => ({
  id: r.id,
  place_id: r.place_id,
  facility_id: r.facility_id,
  facility: r.facility_type,
  place: r.place_name,
  problem: r.problem,
  desc: r.description,
  status: r.status,
  note: r.admin_note,
  by: r.user_name,
  photo_url: absUrl(req, r.photo_url),
  created_at: r.created_at,
});

module.exports = { REPORT_SELECT, reportJson };
