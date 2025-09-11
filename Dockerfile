# Use a lightweight Node.js image based on Alpine Linux
FROM node:20 AS build

# Set the working directory inside the container
WORKDIR /app

# Copy dependency definition files (package.json and optionally package-lock.json)
COPY package*.json ./

# Install project dependencies using npm with faster options
RUN npm install --legacy-peer-deps --prefer-offline --no-audit

# Copy the rest of the application code
COPY . ./
RUN rm -rf nginx/nginx.conf

RUN rm -rf src/environments/environment.ts
ARG API_URL
RUN echo "export const environment = {" \
         "production: true," \
         "apiUrl: '${API_URL}'" \
       "};" > src/environments/environment.ts

# Build the Angular app for production (creates the optimized /build folder)
RUN npm run build --prod

# Deploy the application with Nginx
FROM nginx:alpine

# Copy the app from the build stage to the Nginx directory
COPY --from=build /app/dist/angular-conduit /usr/share/nginx/html

COPY /nginx/nginx.conf /etc/nginx/conf.d/default.conf

# Expose internal port 80
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]
