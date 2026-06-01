pipeline {
    agent any

    environment {
        IMAGE_NAME = "aayatwebtech"
    }

    stages {

        stage('Detect Branch') {
            steps {
                script {
                    if (env.BRANCH_NAME == 'dev') {
                        env.CONTAINER_NAME = "aayatwebtech-dev"
                        env.PORT = "3001"
                        env.DOMAIN = "dev.aayatwebtech.com"
                    }
                    else if (env.BRANCH_NAME == 'beta') {
                        env.CONTAINER_NAME = "aayatwebtech-beta"
                        env.PORT = "3002"
                        env.DOMAIN = "beta.aayatwebtech.com"
                    }
                    else if (env.BRANCH_NAME == 'production') {
                        env.CONTAINER_NAME = "aayatwebtech-prod"
                        env.PORT = "3000"
                        env.DOMAIN = "aayatwebtech.com"
                    }
                }
            }
        }

        stage('Checkout Code') {
            steps {
                git branch: env.BRANCH_NAME,
                    url: 'https://github.com/avnishtomar/aayatwebtech-website.git'
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
            }
        }

        stage('Build App') {
            steps {
                sh 'npm run build'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${BRANCH_NAME} ."
            }
        }

        stage('Deploy Container') {
            steps {
                sh """
                docker stop ${CONTAINER_NAME} || true
                docker rm ${CONTAINER_NAME} || true

                docker run -d \
                --name ${CONTAINER_NAME} \
                -p ${PORT}:3000 \
                -e NODE_ENV=${BRANCH_NAME} \
                ${IMAGE_NAME}:${BRANCH_NAME}
                """
            }
        }

        stage('Cleanup') {
            steps {
                sh 'docker image prune -f'
            }
        }
    }

    post {
        success {
            echo "🚀 Deployment successful on ${DOMAIN}"
        }
        failure {
            echo "❌ Deployment failed on ${BRANCH_NAME}"
        }
    }
}