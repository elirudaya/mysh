json.extract! event,
  :id,
  :title,
  :description,
  :date,
  :city,
  :address,
  :capacity

  json.status_label event.status_label

if event.image.attached?
  json.image_url rails_blob_url(event.image)
else
  json.image_url nil
end
