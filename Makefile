.PHONY: build install uninstall clean run

# Build the app
build:
	@echo "Building Moment..."
	@xcodebuild -project Moment.xcodeproj -scheme Moment -configuration Release -derivedDataPath build ONLY_ACTIVE_ARCH=NO CODE_SIGN_IDENTITY="-" -quiet
	@echo "Build complete: build/Build/Products/Release/Moment.app"

# Install to /Applications
install: build
	@echo "Installing to /Applications..."
	@rm -rf /Applications/Moment.app
	@cp -R build/Build/Products/Release/Moment.app /Applications/
	@echo "Installed! You can now find Moment in Spotlight or Applications folder."

# Uninstall
uninstall:
	@echo "Uninstalling Moment..."
	@rm -rf /Applications/Moment.app
	@rm -rf ~/Library/Application\ Support/Moment
	@rm -f ~/Library/Preferences/com.moment.app.plist
	@echo "Uninstalled."

# Clean build artifacts
clean:
	@echo "Cleaning..."
	@rm -rf build
	@rm -rf ~/Library/Developer/Xcode/DerivedData/Moment-*
	@echo "Clean complete."

# Run the app directly (without installing)
run: build
	@echo "Running Moment..."
	@open build/Build/Products/Release/Moment.app
