{{- define "s3Uploader" -}}
- name: upload
  image: minio/mc
  env:
    - name: MINIO_ENDPOINT
      value: {{ .storage.host }}
    - name: MINIO_ACCESS_KEY
      value: {{ .storage.accessKey }}
    - name: MINIO_SECRET_KEY
      value: {{ .storage.secretKey }}
    - name: MINIO_BUCKET
      value: {{ .storage.bucket }}
    - name: MINIO_PREFIX
      value: "{{ .storage.prefix }}/{{ .dbName }}"
    - name: RETENTION
      value: {{ .retention }}
  command:
    - /bin/sh
    - -c
    - |
      set -e

      echo "▶ Configure MinIO client"
      mc alias set minio "$MINIO_ENDPOINT" "$MINIO_ACCESS_KEY" "$MINIO_SECRET_KEY"

      echo "▶ Cleanup old backups (retention=$RETENTION)"
      mc rm --recursive --force --older-than "$RETENTION" \
        minio/$MINIO_BUCKET/$MINIO_PREFIX/ || true

      echo "▶ Uploading new backups"
      mc cp /backup/*.sql.gz minio/$MINIO_BUCKET/$MINIO_PREFIX/
      echo "✅ Upload completed"
  volumeMounts:
    - name: backup-data
      mountPath: /backup
{{- end }}
