pipeline {
    agent any

    environment {
        IMAGE_NAME = "aayatwebtech"
        DOCKER_NETWORK = "aayat-network"
    }

    stages {

        stage('Setup Environment') {
            steps {
                script {

                    if (env.JOB_NAME == 'aayatwebtech-dev') {
                        env.BRANCH_NAME = "dev"
                        env.CONTAINER_NAME = "aayatwebtech-dev"
                        env.DOMAIN = "dev.aayatwebtech.com"
                    }
                    else if (env.JOB_NAME == 'aayatwebtech-beta') {
                        env.BRANCH_NAME = "beta"
                        env.CONTAINER_NAME = "aayatwebtech-beta"
                        env.DOMAIN = "beta.aayatwebtech.com"
                    }
                    else if (env.JOB_NAME == 'aayatwebtech-production') {
                        env.BRANCH_NAME = "production"
                        env.CONTAINER_NAME = "aayatwebtech-prod"
                        env.DOMAIN = "aayatwebtech.com"
                    }
                    else {
                        error("Unknown Jenkins Job: ${env.JOB_NAME}")
                    }

                    echo "Job Name: ${env.JOB_NAME}"
                    echo "Branch: ${env.BRANCH_NAME}"
                    echo "Container: ${env.CONTAINER_NAME}"
                    echo "Domain: ${env.DOMAIN}"
                }
            }
        }

        stage('Checkout Code') {
            steps {
                git(
                    branch: env.BRANCH_NAME,
                    url: 'https://github.com/avnishtomar/aayatwebtech-website.git'
                )
            }
        }

        stage('Build Docker Image') {
            steps {
                sh """
                    docker build \
                    -t ${IMAGE_NAME}:${env.BRANCH_NAME} .
                """
            }
        }

        stage('Deploy Container') {
            steps {
                sh """
                    docker stop ${CONTAINER_NAME} || true
                    docker rm ${CONTAINER_NAME} || true

                    docker run -d \
                      --name ${CONTAINER_NAME} \
                      --network ${DOCKER_NETWORK} \
                      --restart unless-stopped \
                      -e NODE_ENV=${env.BRANCH_NAME} \
                      ${IMAGE_NAME}:${env.BRANCH_NAME}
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
            echo "Deployment successful on ${env.DOMAIN}"
        }

        failure {
            echo "Deployment failed for ${env.JOB_NAME}"
        }
    }
}