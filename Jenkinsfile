pipeline {
    agent any

    parameters {
        choice(
            name: 'BRANCH_NAME',
            choices: ['dev', 'beta', 'production'],
            description: 'Select branch to deploy'
        )
    }

    environment {
        IMAGE_NAME = "aayatwebtech"
    }

    stages {

        stage('Setup Environment') {
            steps {
                script {

                    if (params.BRANCH_NAME == 'dev') {
                        env.CONTAINER_NAME = "aayatwebtech-dev"
                        env.PORT = "3001"
                        env.DOMAIN = "dev.aayatwebtech.com"
                    }
                    else if (params.BRANCH_NAME == 'beta') {
                        env.CONTAINER_NAME = "aayatwebtech-beta"
                        env.PORT = "3002"
                        env.DOMAIN = "beta.aayatwebtech.com"
                    }
                    else if (params.BRANCH_NAME == 'production') {
                        env.CONTAINER_NAME = "aayatwebtech-prod"
                        env.PORT = "3000"
                        env.DOMAIN = "aayatwebtech.com"
                    }

                    echo "Branch: ${params.BRANCH_NAME}"
                    echo "Container: ${env.CONTAINER_NAME}"
                    echo "Port: ${env.PORT}"
                }
            }
        }

        stage('Checkout Code') {
            steps {
                git(
                    branch: params.BRANCH_NAME,
                    url: 'https://github.com/avnishtomar/aayatwebtech-website.git'
                )
            }
        }

        stage('Build Docker Image') {
            steps {
                sh """
                    docker build \
                    -t ${IMAGE_NAME}:${params.BRANCH_NAME} .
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
                      --restart unless-stopped \
                      -p ${PORT}:3000 \
                      -e NODE_ENV=${params.BRANCH_NAME} \
                      ${IMAGE_NAME}:${params.BRANCH_NAME}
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
            echo "Deployment successful on ${DOMAIN}"
        }

        failure {
            echo "Deployment failed for ${params.BRANCH_NAME}"
        }
    }
}