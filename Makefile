ifneq (,$(wildcard ./.env))
    include .env
    export
endif

BUILD_DIR = build
APP_ZIP = $(BUILD_DIR)/$(APP_NAME).zip

# Files/dirs to exclude from zip
ZIP_EXCLUDE = -x "*.git*" -x "*.DS_Store*" -x "*.pkg" -x "*.zip" -x "README*"

zip:
	@echo "Ensuring $(BUILD_DIR) directory exists..."
	@mkdir -p $(BUILD_DIR)
	@echo "Zipping all files and folders in root into $(APP_ZIP)..."
	zip -r "$(APP_ZIP)" . $(ZIP_EXCLUDE)

deploy: zip
	@echo "Deploying to Roku at $(ROKU_DEV_IP)..."
	curl --digest -u "$(ROKU_DEV_USERNAME):$(ROKU_DEV_PASSWORD)" \
	     -F "mysubmit=Install" \
	     -F "archive=@$(APP_ZIP)" \
	     "http://$(ROKU_DEV_IP)/plugin_install"
	@echo "Deployment complete."

clean:
	@echo "Cleaning up zip file in $(BUILD_DIR)..."
	rm -f "$(APP_ZIP)"

remove:
	@echo "Removing app from Roku at $(ROKU_DEV_IP)..."
	curl -v -u "$(ROKU_DEV_USERNAME):$(ROKU_DEV_PASSWORD)" \
	     -F "mysubmit=Delete" \
	     -F "archive=" \
	     "http://$(ROKU_DEV_IP)/plugin_install"
	@echo "Removal complete."
