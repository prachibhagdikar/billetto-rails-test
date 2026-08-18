module Billetto
    module Errors
        class ApiError < StandardError
        end

        class AuthenticationError < ApiError
        end

        class InvalidResponseError < ApiError
        end
    end
end
