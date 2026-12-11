# ponytail: one bytea row per file. Move to object storage if pictures get large.
module ActiveStorage
  class Service::DatabaseService < Service
    def upload(key, io, checksum: nil, **)
      io.rewind if io.respond_to?(:rewind)
      data = io.read
      if checksum && Digest::MD5.base64digest(data) != checksum
        raise ActiveStorage::IntegrityError
      end

      row = ActiveStorageFile.find_or_initialize_by(key: key)
      row.data = data
      row.save!
    end

    def download(key)
      data = data_for(key)
      if block_given?
        yield data
      else
        data
      end
    end

    def download_chunk(key, range)
      data_for(key).byteslice(range)
    end

    def delete(key)
      ActiveStorageFile.where(key: key).delete_all
    end

    def delete_prefixed(prefix)
      like = "#{ActiveRecord::Base.sanitize_sql_like(prefix)}%"
      ActiveStorageFile.where("key LIKE ?", like).delete_all
    end

    def exist?(key)
      ActiveStorageFile.exists?(key: key)
    end

    private
      def data_for(key)
        row = ActiveStorageFile.find_by(key: key)
        raise ActiveStorage::FileNotFoundError unless row

        row.data
      end
  end
end

class ActiveStorageFile < ApplicationRecord
  self.record_timestamps = false
end
